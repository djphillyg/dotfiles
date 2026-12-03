---
name: review-branches
description: Use when asked to review one or more branches or their PRs in parallel as separate Claude Code sessions — "review these branches", "open a review session for teammate/foo", "make worktrees for X and Y and review them", "get a fresh session to post a review on PR #N" — on this machine (tmux, gh CLI).
---

# Review Branches

Each named branch becomes a linked worktree handed to its own named Claude Code session, which runs `superpowers:requesting-code-review` and posts the verified review as **one** top-level PR comment.

**Core principle:** this session orchestrates; it never reviews and never enters a worktree. `bash scripts/review-branches.sh` does the deterministic part in seconds per branch; the spawned sessions do the reviewing.

## Composition

Two skills do the work; this one fixes the choices they leave open.

**REQUIRED SUB-SKILL: superpowers:using-git-worktrees** — invoke it, then run the script, which executes its steps per branch with these bindings:

| Its step | Binding here |
|---|---|
| 0 Detect existing isolation | A worktree already on the branch is reused (`git worktree list --porcelain`), never re-created |
| 1a Native tool | Does not apply: `EnterWorktree` / `--worktree` / `--tmux` move or create for *this* session; N new sessions are wanted |
| 1b Directory | The repo's existing worktree dir (`.claude/worktrees/` here; `teammate/foo` → `teammate-foo`), `git check-ignore` enforced |
| 2 Setup | `make worktree-setup` when the target exists, else the lockfile's installer; lockfile churn restored |
| 3 Baseline tests | Not run by the orchestrator; the spawned reviewer may run the suite (read-only) |

**REQUIRED SUB-SKILL, in each spawned session: superpowers:requesting-code-review** — `review-prompt.md`, rendered per branch, is the session's first message. Its first line invokes the skill (a slash command at the start of the initial prompt is parsed as one, the rest is its arguments — `claude -p "/review-branches …"` echoes the loaded skill's name, so no re-verification is needed) and the rest carries the caveat: verify findings, then exactly one `gh pr comment --body-file`. A branch with no open PR gets the file-only variant: same body, written to `~/.cache/review-branches/<slug>/review.md` instead of posted.

## Workflow

1. Collect the branch names, and `--repo PATH` when the target is not the current repo. Do not `cd` anywhere: a Bash `cd` relocates this session.
2. Invoke `superpowers:using-git-worktrees`. The user asked for worktrees, so state the bindings above instead of its consent question.
3. Preview, sandboxed: `bash ~/.claude/skills/review-branches/scripts/review-branches.sh --dry-run BRANCH...`. Sandboxed `gh` cannot reach GitHub, so the PR column reads `unknown`; the real run resolves it (or check first with `gh pr list --head BRANCH --state all`, sandbox off).
4. Run it for real **with the sandbox disabled, as one command**: fetch (TLS), `worktree add` (`.git/config`), `uv sync` (`~/.cache/uv`), `gh` (TLS), `tmux` (its socket) and the process listing that confirms sessions (`pgrep`, `lsof -p`) are all denied inside it. Extra `claude` flags go after `--`. A force-pushed branch is moved to origin automatically when every local commit has an upstream equivalent; when the script warns "commits with no upstream equivalent", add `--refresh` only if that local work is disposable. `--help` lists the other flags.
5. Each launched branch is a tmux window `review:<branch>` in the session you run from, opened in the background; a 🔴 lands on it when its Claude needs someone. Outside tmux nothing opens and the launch commands are printed instead.
6. Relay the summary table: which branches launched and which were skipped (missing, PR merged, already in the base, path occupied) and why. The script confirms each session by its process cwd and names the transcript dir (`~/.claude/projects/<cwd slug>/`) whose appearance is the sandbox-readable sign it started; `ListAgents` cross-checks from a top-level session.

## Common mistakes

| Mistake | Reality |
|---|---|
| Re-deriving the pipeline by hand | Baseline without the script: 20 tool calls and 8 minutes to *plan* two branches. Run the script. |
| `git reset --hard` to "refresh" an existing worktree | Refused on this machine. The script fast-forwards or `reset --keep`s, which aborts before losing work. |
| Reviewing a merged branch | Its merge-base is its own tip: empty diff, and the comment would land on a closed PR. The script skips it; offer open branches instead. |
| Trusting the sandboxed dry-run's PR column | `unknown` means gh was unreachable, not that there is no PR. |
| Verifying with `pgrep -f 'claude --name'` | `claude` rewrites its argv; `ps` shows a bare `claude`. Match on cwd (`lsof -a -d cwd -p PID`) or the transcript dir, as the script does. |
| Inline review comments "for precision" | The caveat is one top-level comment. Precision goes in the body as file:line. |
