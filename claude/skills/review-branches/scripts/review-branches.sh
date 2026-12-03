#!/usr/bin/env bash
# review-branches.sh — one worktree + one named Claude Code review session per branch.
#
#   bash review-branches.sh [options] BRANCH [BRANCH...] [-- CLAUDE_FLAGS...]
#
# For each BRANCH (a branch on `origin`):
#   1. ensure a linked worktree exists for it (reuse one if present),
#   2. run the project's worktree setup (`make worktree-setup` when the target exists,
#      otherwise the lockfile-appropriate install),
#   3. look up its open PR,
#   4. render the review prompt (review-prompt.md beside this script), and
#   5. open a tmux window "review:BRANCH" in your session (in the background: the session you're in
#      stays where it is) and type `claude --name BRANCH "<prompt>"` into its shell, then confirm
#      each new claude process's cwd is its worktree (ps strips claude's argv, so cwd via lsof is
#      the check). Outside tmux it opens nothing and prints the command to run yourself.
#
# A branch whose PR is MERGED, or whose origin tip is already contained in origin/BASE, is skipped:
# the merge-base is its own tip and there is nothing to review. A local tip that diverged from
# origin (force-push) is moved to origin with `git reset --keep` when every local commit is
# patch-equivalent to one upstream; otherwise it is left alone with a warning unless --refresh.
#
# Options
#   --repo PATH          repo (any checkout or worktree of it); default: the repo containing $PWD
#   --base REF           base branch for the merge-base; default: origin's HEAD (usually main)
#   --worktree-dir DIR   where linked worktrees live, relative to the main checkout;
#                        default: the first existing of .claude/worktrees, .worktrees, worktrees
#   --state-dir DIR      per-branch prompt/review files; default: ~/.cache/review-branches
#   --refresh            move a diverged worktree to origin/BRANCH with `git reset --keep` even when
#                        it has local commits with no upstream equivalent (default: warn, keep tip)
#   --no-setup           skip step 2
#   --no-launch          do steps 1-4, print the launch command instead of opening a window
#   --dry-run            print every mutating command instead of running it
#   -h, --help
#
# Must run OUTSIDE the Claude Code Bash sandbox: `git fetch` (TLS), `git worktree add`
# (.git/config), `uv sync` (~/.cache/uv), `gh` (TLS), `tmux` (its socket) and the process
# listing used to confirm sessions (`pgrep`, `lsof -p`) are all denied inside it. `--dry-run`
# works sandboxed, but then the PR column reads "unknown".
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
TEMPLATE="$SCRIPT_DIR/../review-prompt.md"

REPO_ARG=""; BASE_REF=""; WT_DIR_ARG=""; STATE_DIR="${REVIEW_BRANCHES_STATE_DIR:-$HOME/.cache/review-branches}"
DO_SETUP=1; DO_LAUNCH=1; DRY_RUN=0; REFRESH=0
BRANCHES=(); CLAUDE_FLAGS=()

usage() { sed -n '2,/^set -euo/p' "$0" | sed '$d' | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --repo) REPO_ARG="$2"; shift 2 ;;
    --base) BASE_REF="$2"; shift 2 ;;
    --worktree-dir) WT_DIR_ARG="$2"; shift 2 ;;
    --state-dir) STATE_DIR="$2"; shift 2 ;;
    --refresh) REFRESH=1; shift ;;
    --no-setup) DO_SETUP=0; shift ;;
    --no-launch) DO_LAUNCH=0; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; CLAUDE_FLAGS=("$@"); break ;;
    -*) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) BRANCHES+=("$1"); shift ;;
  esac
done
[ ${#BRANCHES[@]} -gt 0 ] || { echo "error: at least one BRANCH is required" >&2; usage >&2; exit 2; }
[ -f "$TEMPLATE" ] || { echo "error: prompt template not found at $TEMPLATE" >&2; exit 1; }

log()  { printf '\033[1;34m[review-branches]\033[0m %s\n' "$*" >&2; }
warn() { printf '\033[1;33m[review-branches] warning:\033[0m %s\n' "$*" >&2; }
run()  { if [ "$DRY_RUN" = 1 ]; then printf '+ %q' "$1" >&2; shift; for a in "$@"; do printf ' %q' "$a" >&2; done; printf '\n' >&2; else "$@"; fi; }
run_in() { local d="$1"; shift; if [ "$DRY_RUN" = 1 ]; then printf '+ (cd %q && ' "$d" >&2; printf '%q ' "$@" >&2; printf ')\n' >&2; else (cd "$d" && "$@"); fi; }

# --- repo resolution: any checkout/worktree -> the MAIN checkout (where linked worktrees hang off)
start="${REPO_ARG:-$PWD}"
git -C "$start" rev-parse --git-dir >/dev/null 2>&1 || { echo "error: $start is not inside a git repository" >&2; exit 1; }
MAIN="$(dirname "$(git -C "$start" rev-parse --path-format=absolute --git-common-dir)")"
REPO_NAME="$(basename "$MAIN")"
log "repo: $MAIN"

# --- base ref
if [ -z "$BASE_REF" ]; then
  BASE_REF="$(git -C "$MAIN" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')"
  BASE_REF="${BASE_REF:-main}"
fi

# --- worktree dir (using-git-worktrees §1b: explicit flag > existing project-local dir > .worktrees default)
if [ -n "$WT_DIR_ARG" ]; then
  WT_DIR="$WT_DIR_ARG"
else
  WT_DIR=".worktrees"
  for cand in .claude/worktrees .worktrees worktrees; do
    if [ -d "$MAIN/$cand" ]; then WT_DIR="$cand"; break; fi
  done
fi
# using-git-worktrees §1b safety check: the worktree dir must be ignored, or a worktree ends up committed
if ! git -C "$MAIN" check-ignore -q "$WT_DIR" 2>/dev/null; then
  echo "error: $WT_DIR is not gitignored in $MAIN — add it to .gitignore and commit, then re-run" >&2
  exit 1
fi
log "worktrees under: $MAIN/$WT_DIR  (base: origin/$BASE_REF)"

# --- one fetch for all branches; drop stale worktree entries so the §0 scan is clean
run git -C "$MAIN" fetch origin --prune
run git -C "$MAIN" worktree prune

# --- GitHub identity for PR lookup (best effort; absent when gh can't reach GitHub)
NWO="$(cd "$MAIN" && gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null || true)"
[ -n "$NWO" ] || warn "gh could not resolve owner/repo — PR lookup will be skipped"

mkdir -p "$STATE_DIR" 2>/dev/null || { warn "cannot create $STATE_DIR"; }

declare -a SUMMARY=()
declare -a LAUNCH_CMDS=()
declare -a LAUNCHED_WTS=()
NOT_LAUNCHED=0 # 1 once a branch couldn't open its window: the launch commands are printed at the end

for BRANCH in "${BRANCHES[@]}"; do
  SLUG="${BRANCH//\//-}"                       # teammate/foo -> teammate-foo (the existing convention)
  WT="$MAIN/$WT_DIR/$SLUG"
  log "── $BRANCH"

  # -- the branch must exist somewhere
  HAS_REMOTE=0; HAS_LOCAL=0
  git -C "$MAIN" rev-parse -q --verify "refs/remotes/origin/$BRANCH" >/dev/null && HAS_REMOTE=1
  git -C "$MAIN" rev-parse -q --verify "refs/heads/$BRANCH" >/dev/null && HAS_LOCAL=1
  if [ "$HAS_REMOTE" = 0 ] && [ "$HAS_LOCAL" = 0 ]; then
    warn "$BRANCH: no such branch on origin or locally — skipped"
    SUMMARY+=("$BRANCH	(missing)	-	skipped: branch not found")
    continue
  fi

  # -- using-git-worktrees §0: detect existing isolation — reuse the worktree already on this branch
  EXISTING="$(git -C "$MAIN" worktree list --porcelain | awk -v b="refs/heads/$BRANCH" '/^worktree /{w=$2} /^branch /{if ($2==b) print w}' | head -1)"
  if [ -n "$EXISTING" ]; then
    WT="$EXISTING"
    log "reusing worktree $WT"
  elif [ -e "$WT" ]; then
    warn "$WT exists but is not a worktree of $BRANCH — skipped (remove or rename it first)"
    SUMMARY+=("$BRANCH	$WT	-	skipped: path occupied by another branch")
    continue
  else
    # -- using-git-worktrees §1b: create it (no native tool — those move THIS session; we want N new ones)
    if [ "$HAS_LOCAL" = 1 ]; then
      run git -C "$MAIN" worktree add "$WT" "$BRANCH"
    else
      run git -C "$MAIN" worktree add -b "$BRANCH" "$WT" "origin/$BRANCH"   # sets upstream (writes .git/config)
    fi
  fi

  # -- bring a pre-existing worktree up to origin/BRANCH
  if [ -d "$WT" ] && [ "$HAS_REMOTE" = 1 ]; then
    LOCAL_TIP="$(git -C "$WT" rev-parse --short HEAD)"
    if [ -n "$(git -C "$WT" status --porcelain --untracked-files=no)" ]; then
      warn "$BRANCH: worktree has uncommitted changes — left at $LOCAL_TIP"
    elif git -C "$WT" merge-base --is-ancestor "origin/$BRANCH" HEAD; then
      : # at or ahead of origin — nothing to do
    elif git -C "$WT" merge-base --is-ancestor HEAD "origin/$BRANCH"; then
      run git -C "$WT" merge --ff-only "origin/$BRANCH"
    elif [ "$REFRESH" = 1 ] || ! git -C "$WT" cherry "origin/$BRANCH" HEAD | grep -q '^+'; then
      # diverged (force-push) but every local commit has a patch-equivalent upstream: safe to move
      log "$BRANCH: local tip $LOCAL_TIP diverged from origin/$BRANCH — reset --keep to origin"
      run git -C "$WT" reset --keep "origin/$BRANCH"
    else
      warn "$BRANCH: local tip $LOCAL_TIP has commits with no upstream equivalent — reviewing it as is; pass --refresh to move to origin/$BRANCH"
    fi
  fi

  # -- PR lookup (state-aware): unknown when gh cannot reach GitHub, none when there is no PR
  PR_NUMBER=""; PR_URL=""; PR_STATE="no PR"; PR_COL="none"
  if [ -n "$NWO" ]; then
    PR_JSON="$(gh pr list --repo "$NWO" --head "$BRANCH" --state all --json number,url,state --jq 'sort_by(.state != "OPEN") | .[0] // empty' 2>/dev/null || true)"
    ST="$(printf '%s' "$PR_JSON" | sed -n 's/.*"state":"\([A-Z]*\)".*/\1/p')"
    NUM="$(printf '%s' "$PR_JSON" | sed -n 's/.*"number":\([0-9]*\).*/\1/p')"
    if [ "$ST" = OPEN ]; then
      PR_NUMBER="$NUM"; PR_STATE=OPEN; PR_COL="#$NUM"
      PR_URL="$(printf '%s' "$PR_JSON" | sed -n 's/.*"url":"\([^"]*\)".*/\1/p')"
      log "PR #$PR_NUMBER $PR_URL"
    elif [ "$ST" = MERGED ]; then
      warn "$BRANCH: PR #$NUM is MERGED — nothing to review, skipped"
      SUMMARY+=("$BRANCH	$WT	#$NUM merged	skipped: PR merged")
      continue
    elif [ -n "$ST" ]; then
      PR_STATE="PR #$NUM is $ST"; PR_COL="#$NUM $ST"
      warn "$BRANCH: PR #$NUM is $ST, not open — the session will write its review to a file"
    else
      warn "$BRANCH: no PR — the session will write its review to a file"
    fi
  else
    PR_STATE="PR lookup unavailable"; PR_COL="unknown"
    warn "$BRANCH: PR lookup unavailable (gh unreachable — sandboxed?) — the real run resolves it"
  fi

  # -- nothing to review when the branch is already in the base: merge-base == tip (its PR merged)
  for tip in "refs/remotes/origin/$BRANCH" "refs/heads/$BRANCH"; do
    if git -C "$MAIN" rev-parse -q --verify "$tip" >/dev/null && git -C "$MAIN" merge-base --is-ancestor "$tip" "origin/$BASE_REF"; then
      warn "$BRANCH: $tip is already contained in origin/$BASE_REF (merged) — nothing to review, skipped"
      SUMMARY+=("$BRANCH	$WT	$PR_COL	skipped: already merged into $BASE_REF")
      continue 2
    fi
  done

  # -- using-git-worktrees §2: project setup
  if [ "$DO_SETUP" = 1 ]; then
    if [ -f "$WT/Makefile" ] && make -C "$WT" -n worktree-setup >/dev/null 2>&1; then
      run make -C "$WT" worktree-setup
    elif [ -f "$WT/uv.lock" ]; then
      run_in "$WT" uv sync
    elif [ -f "$WT/package-lock.json" ]; then
      run npm --prefix "$WT" ci
    elif [ -f "$WT/package.json" ]; then
      run npm --prefix "$WT" install
    else
      if [ -d "$WT" ]; then log "no recognised setup for $WT — skipped"; else log "(dry-run: worktree not created yet, setup detection deferred)"; fi
    fi
    # `uv sync` on this box sometimes rewrites uv.lock; that churn must not ride into the review
    if [ "$DRY_RUN" = 0 ]; then
      for lock in uv.lock package-lock.json; do
        if git -C "$WT" status --porcelain -- "$lock" 2>/dev/null | grep -q '^ M'; then
          warn "$lock changed during setup — restoring"
          git -C "$WT" checkout -- "$lock"
        fi
      done
    fi
  fi

  # -- SHAs for the reviewer
  if [ "$DRY_RUN" = 0 ] || [ -d "$WT" ]; then
    HEAD_SHA="$(git -C "$WT" rev-parse HEAD)"
    BASE_SHA="$(git -C "$WT" merge-base "origin/$BASE_REF" HEAD)"
  else
    HEAD_SHA="<head-sha>"; BASE_SHA="<base-sha>"
  fi

  # -- render the prompt
  BRANCH_STATE="$STATE_DIR/$SLUG"
  PROMPT_FILE="$BRANCH_STATE/prompt.md"
  REVIEW_FILE="$BRANCH_STATE/review.md"
  # {{#PR}}…{{/PR}} blocks render only with an open PR; {{^PR}}…{{/PR}} blocks only without one
  render() {
    awk -v has_pr="${PR_NUMBER:+1}" '
      /^\{\{#PR\}\}$/ { skip = (has_pr == ""); next }
      /^\{\{\^PR\}\}$/ { skip = (has_pr != ""); next }
      /^\{\{\/PR\}\}$/ { skip = 0; next }
      !skip { print }' "$TEMPLATE" \
    | sed -e "s|{{BRANCH}}|$BRANCH|g" -e "s|{{REPO}}|${NWO:-$REPO_NAME}|g" -e "s|{{WORKTREE}}|$WT|g" \
          -e "s|{{BASE_REF}}|$BASE_REF|g" -e "s|{{BASE_SHA}}|$BASE_SHA|g" -e "s|{{HEAD_SHA}}|$HEAD_SHA|g" \
          -e "s|{{PR_NUMBER}}|$PR_NUMBER|g" -e "s|{{PR_URL}}|$PR_URL|g" -e "s|{{PR_STATE}}|$PR_STATE|g" \
          -e "s|{{REVIEW_FILE}}|$REVIEW_FILE|g"
  }
  if [ "$DRY_RUN" = 1 ]; then
    log "would write $PROMPT_FILE"
  else
    mkdir -p "$BRANCH_STATE"
    render > "$PROMPT_FILE"
  fi

  # -- launch command; the window's shell reads the prompt from the file, so no prompt text is typed
  LAUNCH="cd $(printf '%q' "$WT") && claude --name $(printf '%q' "$BRANCH")"
  for f in "${CLAUDE_FLAGS[@]+"${CLAUDE_FLAGS[@]}"}"; do LAUNCH+=" $(printf '%q' "$f")"; done
  LAUNCH+=" \"\$(cat $(printf '%q' "$PROMPT_FILE"))\""
  LAUNCH_CMDS+=("$LAUNCH")

  if [ "$DO_LAUNCH" = 1 ] && [ "$DRY_RUN" = 0 ]; then
    if [ -n "${TMUX:-}" ] && command -v tmux >/dev/null 2>&1; then
      # The session of the pane this runs from (TMUX_PANE), so the window lands beside you even
      # when another tmux client was used last. -d: open it in the background; -P: print its pane.
      TARGET=(); [ -n "${TMUX_PANE:-}" ] && TARGET=(-t "$TMUX_PANE")
      SESSION="$(tmux display-message -p "${TARGET[@]+"${TARGET[@]}"}" '#{session_name}')"
      PANE="$(tmux new-window -d -P -F '#{pane_id}' -t "$SESSION:" -n "review:$BRANCH" -c "$WT")"
      # Type the command into the window's own shell, as a tab's `write text` did: the shell has
      # your full setup, and stays open in the worktree after claude exits.
      tmux send-keys -t "$PANE" -l "$LAUNCH"
      tmux send-keys -t "$PANE" Enter
      log "opened tmux window review:$BRANCH in session $SESSION: claude --name '$BRANCH' in $WT"
      LAUNCHED="window opened"
      LAUNCHED_WTS+=("$WT")
    else
      warn "not inside tmux — run the launch command below yourself"
      LAUNCHED="not launched"; NOT_LAUNCHED=1
    fi
  else
    LAUNCHED="not launched"
  fi
  SUMMARY+=("$BRANCH	$WT	$PR_COL	$LAUNCHED")
done

echo
echo "branch	worktree	PR	session"
printf '%s\n' "${SUMMARY[@]}"
if [ "$DO_LAUNCH" = 0 ] || [ "$DRY_RUN" = 1 ] || [ "$NOT_LAUNCHED" = 1 ]; then
  echo
  echo "launch commands:"
  printf '  %s\n' "${LAUNCH_CMDS[@]+"${LAUNCH_CMDS[@]}"}"
fi
if [ "$DO_LAUNCH" = 1 ] && [ "$DRY_RUN" = 0 ] && [ ${#LAUNCHED_WTS[@]} -gt 0 ]; then
  # claude rewrites its argv (ps shows a bare `claude`), so match sessions by cwd, not by --name.
  echo
  echo "sessions (cwd of each running claude, up to 20s):"
  for _ in $(seq 1 10); do
    sleep 2
    CWDS="$(for pid in $(pgrep -x claude 2>/dev/null); do lsof -a -d cwd -p "$pid" -Fn 2>/dev/null | sed -n 's/^n//p'; done | sort -u)"
    missing=0
    for wt in "${LAUNCHED_WTS[@]}"; do printf '%s\n' "$CWDS" | grep -qxF "$wt" || missing=1; done
    [ "$missing" = 0 ] && break
  done
  for wt in "${LAUNCHED_WTS[@]}"; do
    # Claude Code keeps each cwd's transcripts under ~/.claude/projects/<cwd with / and . -> ->; its
    # appearance is the second, sandbox-readable sign that the session started here.
    tdir="$HOME/.claude/projects/$(printf '%s' "$wt" | tr '/.' '--')"
    if printf '%s\n' "$CWDS" | grep -qxF "$wt"; then
      echo "  running   $wt   (transcripts: $tdir)"
    else
      echo "  not seen  $wt   (still starting? check its window; the session is up once $tdir exists)"
    fi
  done
fi
