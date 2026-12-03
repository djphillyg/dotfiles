---
name: prune-merged-worktrees
description: Use when asked to clean up, prune, tidy, or remove stale git worktrees — especially Claude Code's `.claude/worktrees/` — whose branches were merged or whose PRs were closed, or when `git worktree list` has grown long and it is unclear which entries are still live. Also use when someone reaches for `git branch --merged` or `git worktree prune` expecting either to find merged worktrees.
---

# Prune merged worktrees

## Overview

GitHub's PR state is the truth about "merged", not git ancestry. On a repo that
squash- or rebase-merges, a merged branch's local tip is never an ancestor of `main`, so
`git branch --merged` shows a fraction of what merged, and `git worktree prune` only drops
entries whose directory is already gone. The bundled script asks GitHub once, fetches each
merged PR's final head (`refs/pull/N/head` outlives the deleted branch), and accounts for
every local commit before it calls a worktree removable. Anything it cannot prove is a
human's decision.

**The script decides REMOVE. Only the user promotes a REVIEW row. You never do.**

## Steps

1. **Find live sessions.** Run `ListAgents`; every peer session named after a worktree gets
   `--skip <worktree-name>`. `ps` and `lsof` do not see them. If `ListAgents` is not in
   your tool list (subagents lack it), ask the user which worktrees have a session open
   before `--apply`; it only matters for REMOVE rows.
2. **Dry run.** `gh` and `git fetch` fail inside the Bash sandbox, so run it unsandboxed:
   ```bash
   bash ~/.claude/skills/prune-merged-worktrees/scripts/prune_worktrees.sh --skip <name> ...
   ```
   Run it from the main checkout when you can. From inside a worktree it skips that one, so
   the session's own worktree has to be removed later from the main checkout.
3. **Show the table, then stop.** Give the user the REMOVE / REVIEW / KEEP / SKIP / PRUNE
   counts and the rows as the script printed them. Wait for an explicit go.
4. **Apply.** Same flags plus `--apply`. Report the `removed` / `deleted` / `FAILED` lines.

`--tsv` gives machine-readable rows; `--dir` points at a different worktree directory;
`--help` prints the rest.

## What the rows mean

| Row | Meaning | Who acts |
|---|---|---|
| REMOVE | PR merged, tree clean, every local commit is in the PR head (by ancestry, patch-id, or a same-titled PR commit); or no PR and the tip is already in the default branch | `--apply` removes the worktree and `git branch -D`s its branch |
| KEEP | Newest PR is open | Nobody |
| REVIEW | PR closed without merge; no PR; merged but dirty; merged but local commits the PR never had; detached HEAD | The user, row by row |
| SKIP | The worktree the script runs from, or a `--skip` name | Nobody |
| PRUNE | Dead entry, directory gone | `--apply` runs `git worktree prune` |

## Never

- **`git worktree remove --force`.** A dirty tree is REVIEW even when the dirt is "only
  `uv.lock` churn" or "a few scratch `.md` files". The tool cannot tell scratch from a
  58K design doc that was never committed; the user can. Offer to copy the files somewhere
  the user names, then let them decide.
- **Promoting CLOSED-without-merge to REMOVE.** Closed is not abandoned. The remote branch
  still existing does not make the local worktree disposable.
- **Cross-PR reasoning.** "That local commit is an earlier draft of what merged as #X" is a
  note under the REVIEW row, not a reason to remove.
- **Re-deriving the classification by hand** with `range-diff`, `merge-tree`, or commit
  dates. The script finishes 50 worktrees in about 15 seconds. If it says REVIEW, the
  answer is REVIEW.
- **Applying without the dry-run gate**, or removing the worktree your own session runs from.

## Rationalizations seen without this skill

| Excuse | Reality |
|---|---|
| "Dirty only with junk, `--force` is fine" | Deleting untracked files is the user's call. REVIEW. |
| "The remote branch still exists, so nothing local is lost" | Closed-unmerged means the user decides whether the work is dead. |
| "The PR-side commit is newer, so the local one is a stale copy" | Date order is not content. The script matches by patch-id and title; a miss is REVIEW. |
| "I'll batch all removals and a mass `branch -D` in one command" | Dry run first, table to the user, then `--apply`. |
| "No process has that worktree as its cwd" | Claude sessions do not show up in `ps`. Use `ListAgents`. |

## Notes

- Each removed worktree takes its own `.venv` and `.env` with it. They are rebuilt by the
  repo's worktree setup step; there is nothing to save there.
- The script never touches remote branches and never uses `--force`. A removal git refuses
  is reported as `FAILED` and the branch is kept.
- Stashes are repo-global and survive worktree removal.
