# dotfiles: rules for Claude in this repo

Phil's portable Mac setup. Every config file lives here and is linked into `~` by `mise run install`,
following `manifest`. The design is `docs/superpowers/specs/2026-12-02-dotfiles-design.md`; the build
plan is `docs/superpowers/plans/2026-12-02-dotfiles-build.md`; build sessions start from
`docs/setup/kickoff.md`.

## Rules

- **Install through the tasks, never by hand.** Every change to `~` goes through a mise task, and
  every task shows a `--dry-run` before it runs for real. Don't hand-edit or hand-link files in `~`.
- **Every action is a mise task.** An executable file in `tasks/` (run inside this repo) or in
  `config/mise/tasks/` (global, linked to `~/.config/mise/tasks/`, runs from any folder). It has a
  `#MISE description="…"` line and `#USAGE` lines for its flags. mise passes `--dry-run` as
  `usage_dry_run=true`. No Makefile, no loose scripts.
- **Bash 3.2.** Tasks start with `#!/bin/bash` and run on macOS's own bash 3.2: no associative
  arrays, no `mapfile`, no `${var,,}`, no `|&`. Only tasks that run after `brew:install` may use jq.
- **Comment every config line** with what it does. Phil reads these files to learn them.
- **Nothing private in the repo, not even for a minute.** jj snapshots the whole folder on every jj
  command. No client hosts, AWS account numbers, client emails, or names of people and services
  from work. The only work names allowed are the ones in `leak-allow` (`utilbox`, `claude-sso`,
  `claude-login`). Client and machine lines go straight into `~/.config/local-overrides/`.
- **Secrets.** Never ask for, read or print a key's value. Phil types values into
  `mise run secret:add NAME`, which doesn't echo them. Never read `~/.secrets.zsh`. Never run
  `env`, `mise env`, bare `mise set`, or `gh auth token`: each prints secret values.
- **`~/.claude/settings.json` is generated** by `mise run claude:settings`, never linked or edited.
- **Commands the sandbox blocks** (writes in `~` outside the repo, including `~/.claude`; tmux;
  `brew`; installs that download; `git worktree add/remove`; `open`, `osascript`): write them to
  `.superpowers/run/NN.sh`, one commented script per step that `tee`s its output to `NN.log` beside
  it. Show the dry run in your reply first. Then either Phil runs the script, or, when he has said
  so for the session, Claude runs it with the sandbox off and reads the log.
- **Version control is jj**, colocated with git: use jj, not git. New bookmarks are `phil-<slug>`.
  Push only when Phil asks; never move `main` or a non-`phil-` bookmark unless he says so.
- **No attribution.** No "Co-Authored-By" line in commits, no "Generated with Claude Code" in PRs.
- **Keep the learning loop up to date.** A change that adds or changes a key (or a command Phil
  types) also, in the same change: adds its row to KEYS.md, puts it in KEYS.md's "Learning now"
  list (the random tip in new shells reads that list), and adds `- new: <key> <what it does>` to
  LEARNING.md under today's date. A key leaves "Learning now" only when Phil says he knows it
  (then `- mastered: …`); never take one off on your own. There's no limit on the list's length.
- **Tests.** `mise run test` runs shellcheck on every bash file in `tasks/`, `config/mise/tasks/`,
  `lib/`, `config/claude/hooks/` and `config/tmux/`, then `bats tests`. Tests never touch the real `~`: `tests/helpers.bash` gives each one
  an empty `HOME` and puts fake `tmux`, `tmuxinator`, `claude`, `brew` and `code` first on `PATH`.

## Where a new dependency goes

| It is… | It goes in… |
|---|---|
| node, bun | `config/mise/config.toml` |
| a CLI from npm or pipx | `config/mise/config.toml` |
| Python | uv, as today |
| a language only some repos use | that repo's `mise.toml` |
| any other program or app the setup needs on every Mac | `Brewfile`, by hand |
| a program or app for one job, client or Mac | `~/.config/local-overrides/Brewfile`, via `mise run capture` |
| a VS Code extension | `vscode/extensions.txt`, via `mise run capture` |
| something that updates itself (Claude Code) | a task step |
| tmux plugins | `tmux.conf` |
| a key | `mise run secret:add` |
| anything client- or machine-specific | `~/.config/local-overrides/` |
