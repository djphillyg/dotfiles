# Usage report (`mise run usage`)

Picked by Phil 2026-12-08 (approach B). Waiting for his approval of this doc.

## Why

Phil hasn't worked much in this setup yet, so he can't say in advance what will need improving.
This week every fix started with him noticing pain mid-conversation. A report built from what
he actually runs turns that into evidence he reviews on purpose, every week or two.

## Goals

- One command shows which parts of the setup he uses, which he never touches, and where he's
  doing something the slow way, and ends with suggested fixes.
- `--review` hands the report to a Claude that finds patterns the rules miss, talks them over
  with him, and brainstorms the one he picks (the same flow as this week's improvements).

## Non-goals and anti-goals

- No tmux key counting (it would mean wrapping every binding).
- Nothing runs on a schedule and nothing nags; he runs it when he wants.
- **Anti-goal:** the report must never show a whole history line, in the terminal, the saved
  copy or Claude's input. A line can hold a key (`export TOKEN=…`). Only command names, counts,
  and the folders he `cd`s into appear.

## Approaches

- **A. Built-in rules only:** fast, free, the same answer every time, but it only catches the
  patterns written in advance.
- **B. Rules plus a Claude review on request (picked):** Phil can't predict his own patterns, so
  fixed rules alone would miss the interesting ones; a Claude costs a session only when asked.
- **C. Claude only:** dropped; a session just to see counts.

## Design

- **Task:** `config/mise/tasks/usage` (global, runs from any folder). Flags: `--days N` (default
  7), `--review`. Bash 3.2 and awk; no jq.
- **Input:** `${HISTFILE:-~/.zsh_history}` in zsh's extended format (`: <epoch>:<secs>;<cmd>`,
  which oh-my-zsh turns on); lines older than `--days` are skipped. Each command is split on
  `;`, `&&`, `||` and `|`, and only its first word is kept (plus the task name for `mise run`,
  and the subcommand for `wt`, `jj`, `git`, `claude`).
- **Sections:**
  1. *The setup's own commands:* uses of each command KEYS.md lists as a shell command (`wt new`,
     `wt open`, `wt close`, `z`, `keys`, `claude`, `awake`, `yazi`, `micro`, …) and each
     `mise run <task>`, sorted by count.
  2. *Never used in this window:* those with 0 uses.
  3. *Your most-run commands:* the top 15 first words overall.
  4. *Typed the long way:* any `cd <path>` run 10 or more times (suggest `z <last folder>`);
     any first-two-words pair run 10 or more times that isn't already a setup command (an alias or
     task candidate).
  5. *Learning loop:* LEARNING.md `- new:` entries whose shell command now shows up (suggest
     marking them `tried:`). tmux keys are listed as "can't tell from history".
  6. *Suggestions:* one line per finding from 2, 4 and 5.
- **Saved copy:** `~/.config/local-overrides/usage/<YYYY-MM-DD>.md`, so weeks can be compared.
  Never in the repo: folder names can name client work.
- **`--review`:** writes the report, then starts `claude` in this pane with the brief
  `usage/review-prompt.md` and the saved report's path, the way `mise run coach` starts its
  Claude. The brief says: read the report, and the previous one if there is one; name what
  changed; propose at most three improvements, each with the line in the report behind it; ask
  Phil which one; then brainstorm and build it through the repo's usual design → plan → build
  flow. It must not read the history file itself.
- **KEYS.md:** a `mise run usage` row and a "Learning now" line; LEARNING.md `- new:` (the
  learning-loop rule).

## Checks

`--dry-run` says what it would read and write. Then a real run on this Mac's history: every
section prints, no line contains `=` or a full command beyond two words, and the saved copy
lands in the local folder. `mise run doctor` passes (leaks included).

## Left to the builder

The exact list of setup commands (read from KEYS.md's tables, kind `mine`, rows whose keys
start with a lowercase word, or a fixed list in the task if that parse is fragile); the report's
exact layout.
