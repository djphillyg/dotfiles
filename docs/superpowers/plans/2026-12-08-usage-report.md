# Usage report Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans. Steps use checkbox (`- [ ]`) syntax.

**Goal:** `mise run usage [--days N] [--review]` reports how Phil uses the setup and, with `--review`, opens a Claude that proposes improvements.

**Architecture:** one global bash task reading zsh's extended history with awk; a review brief in `usage/review-prompt.md`; reports saved to `~/.config/local-overrides/usage/`.

**Tech Stack:** bash 3.2, awk, mise tasks.

**Spec:** `docs/superpowers/specs/2026-12-08-usage-report-design.md`

## Global Constraints

- Never print, save or pass to Claude a whole history line: only command names (first word, plus
  the task for `mise run` and the subcommand for `wt`/`jj`/`git`/`claude`), counts, and `cd` targets.
- Bash 3.2, no jq; every line commented where it's config; shellcheck clean.
- No bats tests (Phil's rule): dry run, then a real run, then read the output.
- Saved reports live in the local folder, never the repo. Learning-loop rule applies.

## Review Focus

- A history line with `export X=…`, a URL with a token, or a heredoc: nothing past the first word shows.
- Multi-line commands (zsh writes continuation lines without the `: <epoch>` prefix): skipped, not miscounted.
- An empty window (`--days 0`, or a new Mac): every section prints "none", no awk error.
- `cd` with no argument or `cd -`: not counted as a folder.
- `--review` with no previous report: the brief copes.

---

### Task 1: The task, the brief and the cheat-sheet rows

**Files:**
- Create: `config/mise/tasks/usage` (global; linked through `each config/mise`, already in manifest)
- Create: `usage/review-prompt.md`
- Modify: `KEYS.md` (a `mise run usage` row in the shell table; "Learning now"), `LEARNING.md` (`- new:`)

- [ ] **Step 1:** Write the task: `#USAGE flag "--days <n>" default="7"`, `--review`, `-n --dry-run`. awk over `${HISTFILE:-$HOME/.zsh_history}`: keep lines matching `^: [0-9]+:[0-9]+;` with epoch ≥ now − days×86400; split the command on `;`, `&&`, `||`, `|`; per piece take word 1 (and word 2 for `wt jj git claude mise` — for `mise run`, word 3); for `cd`, word 2 unless empty or `-`. Sections 1–6 as the spec lists. Setup commands: the fixed list `wt new, wt open, wt ls, wt close, wt prune, wt layout, z, zi, keys, claude, awake, yazi, micro, glow`, plus `mise run <name>` for every task file under `tasks/` and `config/mise/tasks/` (path → `a:b`, `_default` → its folder). Write the report to stdout and to `$LOCAL_OVERRIDES/usage/<date>.md`.
- [ ] **Step 2:** Write `usage/review-prompt.md` (the spec's `--review` brief; `@REPORT@` and `@PREVIOUS@` replaced by paths). `--review` runs `claude "$(sed … brief)"` from `$DOTFILES`.
- [ ] **Step 3:** `mise run install --dry-run` then `mise run install` (expect one LINK for the task).
- [ ] **Step 4:** `mise run usage --dry-run`, then `mise run usage`. Expected: six sections; then `grep -c '=' ` on the saved report is 0 outside the header, and no line holds more than three words of a command.
- [ ] **Step 5:** KEYS/LEARNING rows; `mise run doctor` passes (keys, leaks).
- [ ] **Step 6:** Commit `usage: a report of what you run, and a Claude review of it`.
