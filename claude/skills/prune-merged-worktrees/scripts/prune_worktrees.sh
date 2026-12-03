#!/usr/bin/env bash
# prune_worktrees.sh — classify every git worktree under <repo>/.claude/worktrees by the
# GitHub state of its branch, and (with --apply) remove the ones whose work is provably
# already on the default branch.
#
#   bash prune_worktrees.sh                 # dry run: print the table, change nothing
#   bash prune_worktrees.sh --apply         # remove the REMOVE rows, then `git worktree prune`
#   bash prune_worktrees.sh --skip NAME     # never touch this worktree (repeatable) — use for
#                                           # worktrees a live Claude session is sitting in
#   bash prune_worktrees.sh --dir PATH      # worktree directory (default <repo>/.claude/worktrees)
#   bash prune_worktrees.sh --tsv           # machine-readable rows instead of the table
#
# Classification (one row per worktree):
#   REMOVE  merged PR + clean tree + every local commit accounted for in the PR head
#           (by ancestry, patch-id, or a same-titled commit), or no PR but the tip is
#           already an ancestor of the default branch
#   KEEP    the branch's newest PR is OPEN
#   REVIEW  anything a human must decide: PR closed without merge, no PR, merged but the
#           tree is dirty, merged but local commits the PR never had, detached HEAD
#   SKIP    the worktree this script runs from, and every --skip name
#   PRUNE   git's own stale entry (directory gone) — `git worktree prune` clears it
#
# --apply removes only REMOVE rows, with `git worktree remove` (never --force) and
# `git branch -D` on its branch. A removal that fails is reported and the branch is kept.
#
# Needs: git, gh (authenticated), jq. Network calls: one `git fetch --prune`, one
# `gh pr list`, one `git fetch` of the merged PRs' refs/pull/N/head.

set -euo pipefail

APPLY=0
TSV=0
WT_DIR=""
SKIPS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --tsv) TSV=1 ;;
    --skip) shift; SKIPS+=("$1") ;;
    --dir) shift; WT_DIR="$1" ;;
    -h|--help) sed -n '2,30p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done

for tool in git gh jq; do
  command -v "$tool" >/dev/null || { echo "missing required tool: $tool" >&2; exit 2; }
done

COMMON_DIR="$(git rev-parse --path-format=absolute --git-common-dir)"
ROOT="$(dirname "$COMMON_DIR")"
[ -n "$WT_DIR" ] || WT_DIR="$ROOT/.claude/worktrees"
HERE="$(git rev-parse --show-toplevel)"
TMP_REF_NS="refs/prune-worktrees-tmp"

cleanup() { git -C "$ROOT" for-each-ref "$TMP_REF_NS" --format='%(refname)' | xargs -n1 git -C "$ROOT" update-ref -d 2>/dev/null || true; }
trap cleanup EXIT

SCRATCH="$(mktemp -d)"
trap 'cleanup; rm -rf "$SCRATCH"' EXIT

log() { echo "$*" >&2; }

# ---- gather -------------------------------------------------------------------------
log "fetching origin (--prune) ..."
git -C "$ROOT" fetch origin --prune --quiet 2>&1 | grep -v 'failed to store' >&2 || true

DEFAULT_BRANCH="$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name 2>/dev/null || echo main)"
BASE="origin/$DEFAULT_BRANCH"

log "listing pull requests ..."
gh pr list --state all --limit 1000 --json number,state,headRefName,headRefOid,mergedAt,url > "$SCRATCH/prs.json"

# newest PR per head branch: <branch>\t<number>\t<state>\t<headRefOid>\t<url>
jq -r 'group_by(.headRefName) | map(max_by(.number)) | .[] | [.headRefName, (.number|tostring), .state, .headRefOid, .url] | @tsv' \
  "$SCRATCH/prs.json" > "$SCRATCH/pr_by_branch.tsv"

pr_for_branch() { awk -F'\t' -v b="$1" '$1==b' "$SCRATCH/pr_by_branch.tsv"; }

# parse `git worktree list --porcelain` into rows: path \t head \t branch-or-"-" \t prunable(0/1)
# ("-" for a detached HEAD, never an empty field: `read` with a tab IFS collapses adjacent
# tabs, which would shift the prunable flag into the branch column)
git -C "$ROOT" worktree list --porcelain | awk '
  /^worktree /{ if (p) print p "\t" h "\t" (b==""?"-":b) "\t" pr; p=$2; h=""; b=""; pr=0 }
  /^HEAD /{ h=$2 }
  /^branch /{ b=$2; sub("refs/heads/","",b) }
  /^prunable/{ pr=1 }
  END{ if (p) print p "\t" h "\t" (b==""?"-":b) "\t" pr }
' > "$SCRATCH/worktrees.tsv"

# one fetch for every merged PR whose branch has a worktree here
: > "$SCRATCH/refspecs"
while IFS=$'\t' read -r path head branch prunable; do
  [ "$branch" != - ] || continue
  case "$path" in "$WT_DIR"/*) ;; *) continue ;; esac
  row="$(pr_for_branch "$branch")"; [ -n "$row" ] || continue
  num="$(cut -f2 <<<"$row")"; state="$(cut -f3 <<<"$row")"
  [ "$state" = MERGED ] && echo "+refs/pull/$num/head:$TMP_REF_NS/$num" >> "$SCRATCH/refspecs"
done < "$SCRATCH/worktrees.tsv"
if [ -s "$SCRATCH/refspecs" ]; then
  log "fetching $(wc -l < "$SCRATCH/refspecs" | tr -d ' ') merged PR heads ..."
  xargs git -C "$ROOT" fetch origin --quiet < "$SCRATCH/refspecs" 2>&1 | grep -v 'failed to store' >&2 || true
fi

# ---- classify -----------------------------------------------------------------------
# rows: action \t name \t branch \t pr \t reason \t path
: > "$SCRATCH/rows.tsv"
emit() { printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$5" "$6" >> "$SCRATCH/rows.tsv"; }

is_skipped() { local n; for n in "${SKIPS[@]+"${SKIPS[@]}"}"; do [ "$n" = "$1" ] && return 0; done; return 1; }

# Every local-only commit must be accounted for in the PR head: same patch (git cherry "-"),
# or — for commits rebased onto a moved base, whose patch-id shifts — a same-titled commit
# among the PR-only commits, each PR commit matched at most once. Prints "<unaccounted> <total>".
account_local_commits() {
  local ref="$1" tip="$2"
  local total; total="$(git -C "$ROOT" rev-list --count "$ref..$tip")"
  [ "$total" -eq 0 ] && { echo "0 0"; return; }
  git -C "$ROOT" log --format='%s' "$tip..$ref" > "$SCRATCH/pr_titles"
  local unaccounted=0 sha title
  while read -r mark sha; do
    [ "$mark" = "+" ] || continue
    title="$(git -C "$ROOT" log -1 --format='%s' "$sha")"
    if grep -qxF -- "$title" "$SCRATCH/pr_titles"; then
      # consume the first matching title so two local commits cannot share one PR commit
      awk -v t="$title" 'BEGIN{done=0} { if (!done && $0==t) { done=1; next } print }' "$SCRATCH/pr_titles" > "$SCRATCH/pr_titles.new"
      mv "$SCRATCH/pr_titles.new" "$SCRATCH/pr_titles"
    else
      unaccounted=$((unaccounted+1))
    fi
  done < <(git -C "$ROOT" cherry "$ref" "$tip")
  echo "$unaccounted $total"
}

while IFS=$'\t' read -r path head branch prunable; do
  [ "$path" = "$ROOT" ] && continue
  case "$path" in "$WT_DIR"/*) ;; *)
    [ "$prunable" = 1 ] && emit PRUNE "$(basename "$path")" "${branch:--}" - "stale entry outside $WT_DIR (directory gone)" "$path"
    continue ;;
  esac
  name="$(basename "$path")"
  short="${head:0:8}"

  if [ "$prunable" = 1 ]; then emit PRUNE "$name" "$branch" - "directory gone; git worktree prune clears it" "$path"; continue; fi
  if [ "$path" = "$HERE" ]; then emit SKIP "$name" "$branch" - "this script is running from here" "$path"; continue; fi
  if is_skipped "$name"; then emit SKIP "$name" "$branch" - "--skip (live session)" "$path"; continue; fi
  if [ "$branch" = - ]; then emit REVIEW "$name" - - "detached HEAD at $short" "$path"; continue; fi

  dirty="$(git -C "$path" status --porcelain 2>/dev/null | wc -l | tr -d ' ')"
  row="$(pr_for_branch "$branch")"

  if [ -z "$row" ]; then
    if git -C "$ROOT" merge-base --is-ancestor "$head" "$BASE" 2>/dev/null; then
      if [ "$dirty" -eq 0 ]; then emit REMOVE "$name" "$branch" - "no PR; tip $short already in $DEFAULT_BRANCH; clean" "$path"
      else emit REVIEW "$name" "$branch" - "no PR; tip in $DEFAULT_BRANCH but $dirty uncommitted change(s)" "$path"; fi
    else
      ahead="$(git -C "$ROOT" rev-list --count "$BASE..$head")"
      emit REVIEW "$name" "$branch" - "no PR; $ahead commit(s) not in $DEFAULT_BRANCH; $dirty uncommitted" "$path"
    fi
    continue
  fi

  num="$(cut -f2 <<<"$row")"; state="$(cut -f3 <<<"$row")"; pr="#$num"
  case "$state" in
    OPEN)   emit KEEP "$name" "$branch" "$pr" "PR open; $dirty uncommitted" "$path" ;;
    CLOSED) emit REVIEW "$name" "$branch" "$pr" "PR closed without merge; $dirty uncommitted" "$path" ;;
    MERGED)
      ref="$TMP_REF_NS/$num"
      if ! git -C "$ROOT" rev-parse -q --verify "$ref" >/dev/null; then
        emit REVIEW "$name" "$branch" "$pr" "merged, but refs/pull/$num/head could not be fetched" "$path"; continue
      fi
      if [ "$dirty" -gt 0 ]; then emit REVIEW "$name" "$branch" "$pr" "merged, but $dirty uncommitted change(s)" "$path"; continue; fi
      read -r unaccounted total <<<"$(account_local_commits "$ref" "$head")"
      if [ "$total" -eq 0 ]; then emit REMOVE "$name" "$branch" "$pr" "merged; tip $short is in the PR head" "$path"
      elif [ "$unaccounted" -eq 0 ]; then emit REMOVE "$name" "$branch" "$pr" "merged; $total local commit(s) all matched in the PR head by patch or title" "$path"
      else emit REVIEW "$name" "$branch" "$pr" "merged, but $unaccounted of $total local commit(s) are not in the PR head" "$path"; fi ;;
    *) emit REVIEW "$name" "$branch" "$pr" "unexpected PR state $state" "$path" ;;
  esac
done < "$SCRATCH/worktrees.tsv"

# ---- report -------------------------------------------------------------------------
order() { case "$1" in REMOVE) echo 0;; PRUNE) echo 1;; REVIEW) echo 2;; KEEP) echo 3;; SKIP) echo 4;; *) echo 5;; esac; }
while IFS=$'\t' read -r action rest; do printf '%s\t%s\t%s\n' "$(order "$action")" "$action" "$rest"; done < "$SCRATCH/rows.tsv" \
  | sort -t$'\t' -k1,1n -k3,3 | cut -f2- > "$SCRATCH/sorted.tsv"

if [ "$TSV" = 1 ]; then
  printf 'action\tworktree\tbranch\tpr\treason\tpath\n'; cat "$SCRATCH/sorted.tsv"
else
  printf '%-7s %-52s %-6s %s\n' ACTION WORKTREE PR REASON
  while IFS=$'\t' read -r action name branch pr reason path; do
    printf '%-7s %-52s %-6s %s\n' "$action" "$name" "$pr" "$reason"
    [ "$branch" != "$name" ] && [ "$branch" != - ] && printf '%-7s   branch: %s\n' "" "$branch"
  done < "$SCRATCH/sorted.tsv"
  echo
  echo "worktree dir: $WT_DIR   default branch: $DEFAULT_BRANCH"
  cut -f1 "$SCRATCH/sorted.tsv" | sort | uniq -c | awk '{printf "  %s %s\n", $2, $1}'
fi

# ---- apply --------------------------------------------------------------------------
[ "$APPLY" = 1 ] || { log; log "dry run — nothing changed. Re-run with --apply to remove the REMOVE rows."; exit 0; }

removed=0; failed=0
while IFS=$'\t' read -r action name branch pr reason path; do
  [ "$action" = REMOVE ] || continue
  if git -C "$ROOT" worktree remove "$path"; then
    log "removed  $name"
    removed=$((removed+1))
    if [ "$branch" != - ]; then
      git -C "$ROOT" branch -D "$branch" >/dev/null && log "deleted  branch $branch" || log "kept     branch $branch (delete failed)"
    fi
  else
    log "FAILED   $name — left in place, branch kept (git refused without --force; inspect it)"
    failed=$((failed+1))
  fi
done < "$SCRATCH/sorted.tsv"
git -C "$ROOT" worktree prune
log
log "done: removed $removed worktree(s), $failed failed, stale entries pruned."
