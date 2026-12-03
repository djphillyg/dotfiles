# Design: a portable Mac setup, built with Claude

Date: 2026-12-02. Status: approved by Phil on 2026-12-02.

This design is read with two companion files:

- `docs/brainstorm/01-synthesis.md` explains how Setup A's repo (`~/repos/dotfiles`)
  and Setup B's repo (`~/repos/dotf/dotfiles`) work, and what is on this Mac
  today. Its section 8 lists facts tested on this Mac.
- `docs/brainstorm/02-feature-inventory.md` is the decision record. Every
  feature has a row ID (A1, D14, …) and a recommendation. This design refers to
  rows by ID. If this design and the record disagree, this design wins and the
  record gets corrected.

## 1. Intent

Phil wants one private repo that rebuilds his working Mac with one command.
It covers packages, shell, terminal, tmux, editors, git and jj, Claude Code
and VS Code. The next laptop or client then means a copy, not a rebuild. He
also wants to move toward working mostly in the terminal, like his coworkers
Setup A and Setup B, without having to learn vim first. And he wants to learn the
keybindings while he builds the setup with Claude, not from a manual
afterwards.

So the repo has two jobs:

1. **Install and configure everything** through mise tasks. His must-have:
   "everything must be folded into mise… mise tasks should be the backbone."
2. **Teach him the keys.** A help layer shows each key when he needs it and
   improves as he learns.

The build is part of the learning. Phil drives and Claude pairs with him, one
phase at a time, on this Mac.

What it's built from: Setup B's skeleton (mise tasks plus a manifest of files),
Setup A's contents (a Brewfile, global mise config, layouts, `wt`, Claude hooks),
everything on this Mac today, and a learning layer that neither of them has.

## 2. Goals

What the first setup session delivers. Phil said it on 2026-12-02: "the
dotfiles fully set up with all of the recommendations of the features
installed, with the unified Setup B mise installer alongside the features that we
agreed upon from both Setup A and Setup B's setup, with basic understanding of how
to navigate the tmux branch."

- **G1. One command.** `mise run setup` installs everything on a Mac that has
  Homebrew, mise and the repo, and it's safe to re-run.
- **G2. Nothing installed by hand goes unrecorded.** Every package and
  extension is declared in the repo. Tasks report drift in both directions
  (`brew:audit`, `capture`, `doctor`).
- **G3. One folder for local things.** Client- and machine-specific config
  lives in one untracked folder, `~/.config/local-overrides/`, read at
  runtime. `mise run local` proves each file in it is in effect.
- **G4. Keys stay with their project.** Each API key lives in the
  `mise.local.toml` of the repo that uses it and is added with
  `mise run secret:add`. The only exception is a key Phil says is needed
  everywhere (You-5): it goes in the local folder's `mise.toml`. Claude is
  blocked from reading the files that hold keys.
- **G5. One command opens a branch.** `wt new <branch>` (or `wt open`) opens a
  tmux session for it. Claude is on the left, resumed on that branch's
  conversation, the yazi file browser is on the right, and window 2 is a
  shell.
- **G6. Claude Code comes from the repo.** That covers the global CLAUDE.md, a
  generated settings.json, his skills, and a 🔴 on any tmux window whose
  Claude is waiting on him.
- **G7. A help layer.** It has a cheat sheet, a popup, a menu, a tip at shell
  start, a search command, a check that keeps the help current, a learning
  log, and a coach that helps when he asks.
- **G8. Everything agreed is built.** Every Yes and Adapt row in the decision
  record is built and working. Every Lab row is decided by trying it. Phil
  passes the navigation check (K10).

The session is long, most of a day. The progress file (K7) lets it run over
two sittings.

## 3. Non-goals

These are out of this pass. Most are Later rows that can come back.

- Linux, or other operating systems (A18).
- Neovim and vim keys (F2, F3, D5, D27, B14, H9). The layout leaves room to
  add them later.
- A coach that watches in the background, and drills (J9). The coach only
  answers when asked.
- Replacing VS Code. It stays for document-heavy work and for merges.
- Encrypted keys stored in the repo (A27).
- A new prompt (starship, B12), synced history (atuin, B13), a Claude status
  line (H7), the rtk and claude-mem plugins (H13).
- Skills installed by tools (`cpi-grading`, `fleet`,
  `emudhra-ca-remediation`, `synced/`). They stay where their tools put them.

## 4. Anti-goals

Any of these makes the project a failure, even if everything else works.

- **Work breaks.** After every phase, all of these still work: `utilbox` and
  the other remote-box helper, `claude-login` (the Bedrock sign-in), VS Code
  Remote to the remote box, the main work repo's mise tasks, and
  `git fetch` in a client repo.
- **Client details or secret values land in a tracked file.** That covers
  hosts, AWS account IDs, client emails, keys, and the names of people and
  services in the work config. The repo is private, but this holds anyway.
- **Every key ends up in every shell,** as with `~/.secrets.zsh` today. A key
  is global only when Phil says it's needed everywhere.
- **A secret value passes through Claude's conversation** during the build.
- **The cheat sheet and the configs disagree.**
- **Magic Phil can't read.** Every config line he'll open has a short comment
  saying what it does.
- **An override file silently does nothing,** because it's misnamed or
  loaded too early.
- **Phil's home folder changes without his seeing it first.** Every install
  runs `--dry-run` first.
- **Something from today's setup is lost by accident.** The only removals are
  the ones listed in section 5.

## 5. Constraints

- **macOS on Apple silicon only.** This Mac runs mise 2026.8.5, tmux 3.8 and
  jj 0.45.1.
- **mise is the backbone.**
  - Every action is a mise task, an executable file in `tasks/` with
    `#MISE` and `#USAGE` header lines (A1), like Setup B's `tasks/install`.
  - There's no Makefile and no loose scripts.
  - mise also manages the global runtimes and the CLIs from npm and pipx
    (A11).
  - Tasks that run before `brew:install` must work with macOS's built-in
    bash 3.2.
- **Setup B's manifest decides where files go,** with `link`, `each` and `seed`
  modes, `--dry-run` and `--force` (A2–A5).
- **Where the repo lives.** It sits at `~/repos/config-files`. It's a private
  GitHub repo, reached through Phil's ssh alias for his GitHub identity. jj is
  colocated with git. Use jj for version control, with Phil's `phil-`
  bookmark prefix (his `jj` skill).
- **Additive.** The only removals are these, each done with Phil watching and
  only after its replacement works:
  - nvm (it has no node versions), the `wd` plugin, and direnv, both the
    plugin and the formula (B2)
  - `~/.secrets.zsh`, once every key in it has moved (A26)
  - `~/.tmux.conf`, once `~/.config/tmux/tmux.conf` works. tmux keeps reading
    the old file for as long as it exists.
  - `~/.gitconfig`, once its name and email have moved to the local folder.
    Otherwise it loads after the tracked config and wins.
  - the iTerm2 `cc-status` hooks, once Phil has stopped using iTerm2 (H5).
    iTerm2 itself stays installed (C12).
- **Claude's settings file.** Claude Code rewrites `~/.claude/settings.json`,
  so it can't be a symlink. It is generated (H2).
- **What the sandbox blocks.** Claude's sandbox on this Mac blocks:
  - `git worktree add/remove`
  - talking to the tmux server
  - local servers
  - `open` and `osascript`
  - writes outside the repo, including `~/.claude/settings.json`,
    `~/.claude/CLAUDE.md` and `~/.claude/skills`

  Phil runs those commands himself, or approves each one to run outside the
  sandbox.
- **Easy to learn.** Phil is new to keybindings and vim. Everything works with
  the mouse, every key is in the cheat sheet, and nothing needs vim.
- **Big, high-contrast text.** The font is 18–20pt with a high-contrast
  theme. He runs VS Code at size 20 with Default High Contrast and
  accessibility mode on (C7, C8).
- **Claude never sees a secret value.** Phil types values into a task that
  doesn't echo them.

## 6. Approaches

The three ways considered, as presented to Phil:

1. **Capture first, then add one phase at a time, on this Mac. Picked.**
   - Phase 1 moves the current setup into the repo with no change in
     behavior, and the client-specific parts go straight into the local
     folder.
   - Each later phase adds one area, and Phil switches into kitty at phase 2.
   - After every phase, a check confirms the work setup still runs.
   - The risk is that a live work machine changes during the session. Dry
     runs, backups and the after-each-phase check cover that.
   - Phil picked it: "the most interactive for building this up and I have
     the time to do it."
2. **Build everything first, then switch over in one go.**
   - This is the safest for the work machine.
   - But he doesn't learn piece by piece, and the keybinding lab can't happen
     during real work.
   - Every problem also shows up at once, on switch-over day.
3. **Fork Setup A's repo and reshape it.**
   - This is the fastest start.
   - But it inherits Setup A's assumptions: Linux, neovim, his paths, his Claude
     instructions.
   - That makes it harder to learn what's Phil's own.

A dotfiles manager such as chezmoi was ruled out: it would replace the mise
installer, which is a must-have.

## 7. Decisions already made

All decided with Phil on 2026-12-02.

- **Editor approach (You-2, F1 = B).**
  - Browse and read in the terminal: yazi for files, glow for rendered
    markdown.
  - Edit in micro inside the pane, or in VS Code.
  - No vim yet. Phil chose this as "the most flexible."
- **Layout (E1 = B, side by side).**
  - Window 1, `work`: Claude on the left (about 58%), yazi on the right.
  - Window 2, `shell`.
  - He wants to learn to change layouts himself: "hopefully I will learn how
    to configure in the future" (J10).
- **Client and machine config (You-1).** It goes in untracked override files
  read at runtime, like Setup A's, but gathered into one folder and checked
  (A20–A23). In Phil's words, this is mostly "API keys and what not". So
  the keys follow the next decision.
- **Secrets (You-5 = B).** "mise should be the underlying layer for all
  secret management." Each key lives with its project, in `mise.local.toml`.
  The rare key needed everywhere goes in the local folder's `mise.toml`
  (A24–A26).
- **Coaching (You-4).** It's an interactive setup session with Claude first,
  then help only when Phil asks. Drills are Later. "The importance is this
  initial investment to get it set up" (J8, J9).
- **First-session success.** Section 2.
- **Build approach.** Approach 1 (section 6).
- **Commit attribution (You-3, H11): drop it.** No "Co-Authored-By: Claude"
  line in commit messages and no "Generated with Claude Code" line in PR
  descriptions. That's what Setup A and Setup B do. It applies to the build
  session's own commits in this repo as well.

## 8. The design

### 8.1 Repo layout

```
config-files/
  README.md                   the bootstrap (section 8.3) and the everyday commands
  CLAUDE.md                   rules for editing this repo (A17) and where a new dependency goes (A12)
  mise.toml                   [task_config] includes = ["tasks"]
  tasks/                      every action; `mise tasks` lists them
  Brewfile                    every formula and cask (A8)
  KEYS.md                     the cheat sheet (J1)
  LEARNING.md                 what felt awkward, what got swapped, what's mastered (J7)
  config/                     each entry is placed into ~/.config (A6)
    mise/config.toml          global runtimes and CLIs (A11)
    kitty/                    kitty.conf and theme files
    tmux/                     tmux.conf and its helper scripts (🔴 flags, help popup)
    tmuxinator/default.yml    the side-by-side layout
    yazi/                     config, keymap (Enter → micro, O → VS Code), markdown previewer
    micro/                    settings.json, bindings.json
    git/config, git/ignore    git settings and the global ignore list
    jj/config.toml
    claude/hooks/             the tmux 🔴 hook scripts
  zsh/
    zshrc, zprofile           placed at ~/.zshrc and ~/.zprofile
    *.zsh                     one file per topic, sourced by zshrc
  claude/
    CLAUDE.md                 placed at ~/.claude/CLAUDE.md
    settings.json             the shared half of the generated settings
    skills/<name>/            Phil's own skills (E8)
  vscode/
    settings.json, keybindings.json, extensions.txt
  ssh/config                  the shared ssh base, seeded once (G9)
  local-overrides.example/    a template for every local file, every line commented (A21)
  docs/
    brainstorm/               the synthesis and the decision record
    superpowers/specs/        this design
    superpowers/plans/        the build plan
    setup/kickoff.md          the prompt that starts a build session (K6)
    setup/progress.md         where the build is up to (K7)
```

**Tasks:**

| Task | What it does | Rows |
|---|---|---|
| `setup` | the whole install, in order (8.3) | A13 |
| `install` | places files from the manifest; `--dry-run`, `--force`; removes dangling links | A2–A5 |
| `brew:install` | `brew bundle` from the Brewfile | A8 |
| `brew:audit` | lists what's installed but missing from the Brewfile | A9 |
| `capture` | writes hand-installed brew packages and VS Code extensions back into the repo, as a diff to review | A10 |
| `claude:install` | installs Claude Code with its own installer, if missing | — |
| `claude:settings` | generates `~/.claude/settings.json` (8.10) | H2 |
| `vscode:install` | installs the extensions in `vscode/extensions.txt` | F7 |
| `doctor` | reports what's missing or has drifted (8.16); changes nothing | A14 |
| `local` | lists the local files and proves each one is in effect | A22 |
| `local:init` | copies in any missing local file from the templates, and makes the local folder's two links; never overwrites | A21 |
| `secret:add NAME`, `secret:ls`, `secret:rm NAME` | per-project keys (8.11) | A24 |
| `keys` | fuzzy-search the cheat sheet | J5 |
| `keys:check` | fails when the cheat sheet and the configs disagree | J6 |

### 8.2 The manifest

The manifest uses Setup B's format and modes. One change: fields must be split
on something other than spaces, because VS Code's folder is
`~/Library/Application Support/Code/User`. Setup B's `read -r mode src dst`
would split that path in two.

**The rule for choosing a mode:** if an app writes files into its own config
folder, use `each`, so the folder stays real and only the tracked files are
links. This keeps plugins and state out of the repo:

- tpm clones plugins into `~/.config/tmux/plugins`
- micro keeps backups and history in its folder
- yazi installs plugins into its folder
- jj keeps per-repo config in `~/.config/jj/repos/`
- mise needs `config.local.toml` to sit beside `config.toml`

Rows, as a starting point:

| Mode | Repo path | Home path |
|---|---|---|
| link | `zsh/zshrc` | `.zshrc` |
| link | `zsh/zprofile` | `.zprofile` |
| link | `config/git/config` | `.config/git/config` |
| link | `config/git/ignore` | `.config/git/ignore` |
| link | `config/jj/config.toml` | `.config/jj/config.toml` |
| link | `config/mise/config.toml` | `.config/mise/config.toml` |
| each | `config/tmux` | `.config/tmux` |
| link | `config/tmuxinator` | `.config/tmuxinator` |
| each | `config/kitty` | `.config/kitty` |
| each | `config/yazi` | `.config/yazi` |
| each | `config/micro` | `.config/micro` |
| each | `config/claude/hooks` | `.config/claude/hooks` |
| link | `claude/CLAUDE.md` | `.claude/CLAUDE.md` |
| each | `claude/skills` | `.claude/skills` |
| link | `vscode/settings.json` | `Library/Application Support/Code/User/settings.json` |
| link | `vscode/keybindings.json` | `Library/Application Support/Code/User/keybindings.json` |
| seed | `ssh/config` | `.ssh/config` |

**Links into the local folder.** Two links point into
`~/.config/local-overrides/`, not into the repo, so `local:init` makes them:

- `~/.config/mise/config.local.toml` → `mise.toml`
- `~/.config/jj/conf.d/local.toml` → `jj.toml`

**Real files already in the way.** Some home paths already hold a real file,
for example `~/.config/git/ignore` and the VS Code files. Phase 1 copies each
one into the repo first. Then `--force` moves the original to `.bak` and puts
the link in its place.

**Links that get replaced.** `doctor` reports any `link` row whose home path
has turned back into a real file. An app that saves by replacing the file
breaks the link this way.

### 8.3 Fresh Mac and `mise run setup`

**Bootstrap** (the README, run by hand):

1. Install Homebrew with its one-line installer. It installs Apple's command
   line tools as well.
2. `brew install mise`
3. Get GitHub access, then clone to `~/repos/config-files`. A new Mac has no
   ssh key, so either `gh auth login` and clone over HTTPS, or make the key
   and alias first.
4. `cd ~/repos/config-files && mise trust && mise run setup`

**`setup` runs these steps in order:**

1. Install oh-my-zsh if it's missing. It goes first because its installer
   replaces `~/.zshrc`, even when that's a link.
2. `install --dry-run`, shown to Phil, then `install`.
3. `local:init`.
4. `brew:install`.
5. `mise install`, for the global runtimes and CLIs.
6. `claude:install`.
7. `claude:settings`.
8. `vscode:install`.
9. `doctor`.

**What the README lists as manual:**

- sign in to 1Password
- `gh auth login`
- sign in to `claude`, and to AWS SSO through `claude-login`
- fill in the local folder (git identity, work helpers)
- add keys with `secret:add`
- answer macOS's privacy prompts
- open kitty once, so tpm installs the tmux plugins

### 8.4 Shell

- **zsh and oh-my-zsh**, with the robbyrussell theme (B1).
- **Plugins.** Keep `git gh uv node npm pip`. Drop `nvm`, `wd` and `direnv`
  (B2).
- **`~/.zshrc` stays short.** It sets up oh-my-zsh, then sources the topic
  files from `zsh/` in order (B3), and finally
  `~/.config/local-overrides/zshrc` (A20).
- **What the topic files cover** (the builder picks the names):
  - **PATH:** `~/.local/bin`, every uv-managed Python (B15), bun.
  - **mise:** `mise activate`.
  - **Search and jumping:** fzf with its keys (B4) and zoxide (B5).
  - **Claude:**
    - plain `claude` resumes this folder's conversation, and `claude --new`
      starts fresh (B6)
    - `cladue` and `laude` also run `claude` (B7)
    - the tmux window gets named `claude:<folder>` (B8)
  - **Helpers:** `activate` and `code` (B15). `clear` also wipes the
    scrollback (B10).
  - **`wt`** (8.7).
  - **tmux autostart in kitty** (B9). It only starts outside tmux, and not
    in VS Code's terminal. The lab decides between a new session per window
    and attaching to the running one.
  - **Variables:** `EDITOR=micro` (F5). `REPOS=~/repos` (B19).
  - **The tip at shell start** (J4).
- **The work layer (B16)** moves unchanged into the local `zshrc`. That's
  `utilbox` and the other remote-box helper, `claude-sso`, `claude-login`,
  Java 17 and the cache-folder variable. These lines name internal hosts, an
  AWS account and a colleague. The template shows their shape with
  placeholders.
- **`~/.secrets.zsh`.** Its `source` line moves into the local `zshrc` in
  phase 1, so nothing changes. It's removed in the secrets phase.
- **Runtimes (my call).**
  - The global mise config declares node and bun, pinned to the versions
    in use today. So nothing changes, and a new Mac gets the same versions.
  - Homebrew's node and bun stay installed until Phil OKs removing them.
  - Python stays with uv, as today.
  - Java 17 stays in the work layer.

### 8.5 kitty

- **Main terminal.** kitty becomes the main terminal (C1). kitty.conf holds
  only what differs from kitty's defaults, each line with a comment (C2).
- **`shift+enter`** sends the key code that tmux passes on to Claude as "new
  line" (C3, with D13).
- **Tabs, windows and clearing.** `cmd+t` opens a new tab and `cmd+n` a new
  window, both in the current folder (C4). `cmd+k` clears the screen (C5).
- **Font and theme.**
  - The font is a free Nerd Font from Homebrew at 18–20pt (C7). The builder
    shows Phil two or three to pick from.
  - The theme is high-contrast and follows macOS light and dark mode (C8).
- **Clipboard and macOS touches.**
  - Text is copied when selected, and apps may write to the clipboard (C9).
  - The menu bar shows the window title, and kitty quits with its last window
    (C10).
- **ssh.** The "unknown terminal" problem on remote machines gets fixed
  (C13) and tested against the remote box early.
- **iTerm2** stays installed during the switch (C12).
- **Remote control** (C11) is only set up if a skill turns out to need a new
  kitty tab. tmux windows are the default (8.10).
- **Splits.** Who owns them is a lab decision (C6). The lean: tmux owns
  splits, and kitty's `cmd` keys drive tmux (D30).

### 8.6 tmux

The config lives at `~/.config/tmux/tmux.conf` (D29). Every line has a
comment. Here it is by purpose:

- **Prefix.** Decided in the lab (D1). The candidates are `Ctrl-b` (today),
  `Ctrl-a` (Setup A's) and `Ctrl-Space` (Setup B's).
- **Splits.**
  - `prefix |` splits right and `prefix -` splits down, both in the current
    folder (D2).
  - New windows open in the current folder (D3).
- **Moving between panes.** Decided in the lab (D4). The candidate is
  `Alt+arrows` with no prefix, and a mouse click always works. Setup B's
  `Alt+h`/`Alt+l` aren't copied, because they're reversed.
- **Resizing.** `Alt+Shift+arrows`, held to repeat (D6), or drag the border.
- **Zoom.** `prefix z` makes a pane fill the window and back. It's tmux's
  default, listed in the cheat sheet from day one.
- **Windows.** The switching keys are decided in the lab (D7).
- **Mouse.** It's on, with Phil's current drag, double-click and
  triple-click copy bindings, ported from `~/.tmux.conf` (D8).
- **Numbering.** Windows and panes count from 1 and renumber when one
  closes (D9).
- **Reload and sessions.**
  - `prefix r` reloads the config (D10).
  - `prefix s` picks a session with number keys, and `prefix X` kills one
    safely (D11).
- **Clipboard, images and kitty.**
  - Passthrough and OSC 52 for the clipboard and images (D12).
  - Tell tmux what kitty supports: extended keys, links, curly underlines
    and redraw without flicker. Also `escape-time 0` (D13).
- **Seeing where you are.**
  - Inactive panes are dimmed and the active one gets a bright border (D14).
  - The status bar lights up when the prefix is pressed (D15).
- **Status bar.** It shows the session, the folder, the 🔴 summary and the
  time (D16).
- **Plugins.**
  - tpm installs the plugins (D19).
  - resurrect and continuum save the sessions and restore them after a
    reboot, re-running `claude --continue` in Claude panes (D17).
- **Claude windows.**
  - They get readable names (D20).
  - A 🔴 marks any window whose Claude is waiting (D21).
  - `detach-on-destroy off`: closing a session moves you to another one
    (D22).
- **Layout size.** `set -g main-pane-width 58%` gives the side-by-side
  layout its proportions. Checked: tmux 3.8 accepts a percentage.
- **Help.**
  - `prefix ?` opens the cheat sheet in a popup (J2). It replaces tmux's
    built-in key list, which moves into the menu.
  - A menu of Phil's actions shows each key next to its action (D31, J3).
    The lab picks the key that opens it.
- **The local file.** `~/.config/local-overrides/tmux.conf` is sourced last,
  after the plugins load, so nothing undoes it (A23). It sets a marker that
  `mise run local` checks.

### 8.7 Branch sessions: tmuxinator and `wt`

- **The layout.** `config/tmuxinator/default.yml` is the decided layout
  (E1):
  - window `work` uses `main-vertical`, with a `claude` pane and a `yazi`
    pane
  - window `shell` is a plain shell
  - on a project's first start it runs `mise install`, then the repo's
    `setup` task if it has one (E2). That's Setup A's `on_project_first_start`.
- **`wt`** is Setup A's `zsh/worktree.zsh`, ported (E3):
  - Worktrees go in `<repo>/.claude/worktrees/<name>`, where Claude Code
    puts them. Phil's 37 existing worktrees in his main work repo then show
    up in `wt ls` and `wt open`. Setup A's script builds the path from
    `$WORKTREE_HOME/<repo>/<branch>`, so that's the line to change.
  - It keeps `new`, `open`, `close`, `ls`, `prune` and `layout`, fzf
    matching and tab completion.
  - A repo can pick its own layout with `git config wt.layout` (E4).
  - `wt prune` takes on the safety checks of Phil's `prune-merged-worktrees`
    skill. Nothing gets removed without his OK (E5).
  - It works in jj repos, which are all colocated with git, through git
    worktrees (E7).
  - `.claude/worktrees/` goes in the global ignore, so `git status` in the
    main checkout doesn't list the branch folders. jj already skips them.
- **Branch sessions use git, not jj (my call).**
  - Tested on this Mac with jj 0.45.1: inside a git worktree nested in a jj
    repo, `jj root` returns the main checkout. jj doesn't see the branch
    folder's edits, and git does. This already applies to Phil's existing
    worktrees.
  - jj workspaces aren't the answer either. jj 0.45.1 can't create one that
    git can see, so `gh`, delta and VS Code wouldn't work inside it, and it
    wouldn't match the worktrees that `claude -w` creates.
  - So in a branch folder, Phil and Claude use git. jj stays in the main
    checkout.
  - Phil's `jj` skill currently says to use jj whenever `jj root` succeeds.
    It gets a new first check: if `git rev-parse --show-toplevel` differs
    from `jj root`, this is a branch folder, so use git.
  - `wt close` and `wt prune` decide what has merged from git branches and
    the PR's state on GitHub, as `prune-merged-worktrees` already does.
- **Quick one-off sessions** use Claude's built-in `claude -w <name> --tmux`
  (E6).
- **The sandbox** blocks `git worktree` and tmux commands, so Phil runs `wt`
  himself.

### 8.8 The editor pane: yazi, micro, glow, delta, VS Code

- **yazi** (F12) is the right-hand pane.
  - Enter on a file opens it in micro, in the same pane.
  - `O` opens it in VS Code.
  - Markdown shows rendered in the preview, through glow.
  - The mouse works.
- **micro** (F13) has the usual shortcuts: `ctrl+s` saves, `ctrl+q` quits,
  `ctrl+c`/`ctrl+v` copy and paste, and the mouse works. Its config is
  tracked.
- **glow** (F14) renders markdown in the terminal. The cheat-sheet popup
  uses it too.
- **delta** (F15) shows diffs in color, side by side, as the pager for both
  git and jj.
- **`EDITOR=micro`** (F5). `git commit` and `jj describe` open in micro.
  Claude's own environment keeps `JJ_EDITOR=false`, so jj never waits on an
  editor inside Claude.
- **Merges** happen in VS Code's merge editor, for git and jj both (F4).
- **VS Code** (F6–F8):
  - `settings.json` and `keybindings.json` are linked from the repo, for the
    default profile only. The second profile stays as it is.
  - `extensions.txt` is installed by `vscode:install` and kept current by
    `capture`.
  - The lab decides the `cmd+k` chord conflict (F9) and the split keys
    shared with the terminal (F10).
  - `python.defaultInterpreterPath` is the one setting that may be specific
    to this machine. Phase 1 checks it, and moves it out if it is.

### 8.9 Git and jj

- **The git config.** `~/.config/git/config` is tracked (G1, G3). In order,
  it holds:
  - `fetch.prune`, `push.default=current` and `init.defaultBranch=main`
  - delta for diffs and VS Code for merges
  - last, `[include] path = ~/.config/local-overrides/gitconfig`. That file
    holds Phil's name and email, and any per-client `includeIf` rules.
- **`~/.gitconfig` today** holds only his name and email. They move to the
  local file, and the original is backed up and removed (section 5).
  `mise run local` shows which file `user.email` comes from, with
  `git config --show-origin`.
- **Homebrew's git** comes before Apple's on PATH (G2).
- **The global ignore** (G4) keeps today's two lines,
  `.claude/settings.local.json` and `.cc-writes`, and adds:
  - `.DS_Store`
  - `mise.local.toml`
  - `.envrc`
  - `.claude/worktrees/`

  It doesn't take Setup B's `.claude` line, which would hide repos'
  `.claude/skills`.
- **jj** (G5):
  - `~/.config/jj/config.toml` is Phil's current config with the email taken
    out.
  - The email comes from `~/.config/jj/conf.d/local.toml`, which links to
    `~/.config/local-overrides/jj.toml`. Checked: jj 0.45.1 reads
    `conf.d/*.toml`.
  - jj's pager is delta.
- **ssh** (G9):
  - `ssh/config` holds the shared defaults and an
    `Include ~/.config/local-overrides/ssh_config` line. It's seeded once.
  - Phil's existing `~/.ssh/config` holds his GitHub identity aliases, and
    this repo's remote uses one. Seed mode never overwrites a file, so
    phase 1 adds the `Include` line by hand.
  - The host blocks move into the local file only with Phil watching. Then
    `ssh -T` against each alias checks that it still works.
- **The client-onboarding skill.** His company's `git-client-onboarding`
  skill writes to `~/.ssh/config`, `~/.gitconfig` and `~/.gitconfig-<alias>`,
  and puts shell helpers in an oh-my-zsh custom file. All of those are
  untracked, so nothing leaks. But they'd scatter local config outside the
  folder. Two fixes (my call):
  - the global CLAUDE.md tells Claude that client config goes in the local
    folder
  - `mise run local` warns about local config it finds outside it

### 8.10 Claude Code

- **Global CLAUDE.md** (H1). `claude/CLAUDE.md` is linked to
  `~/.claude/CLAUDE.md`. It covers:
  - **How to teach Phil:** plain language, explain while working, one step at
    a time.
  - **Where things go:** client config goes in the local folder, keys go
    through `secret:add`, and Claude never asks for a key's value.
  - **Never print environment values.**
  - **No attribution lines** in commits or PR descriptions (You-3). This
    overrides any default that asks for one, as in Setup A's CLAUDE.md.
  - **Where help lives:** the cheat sheet, the learning log and the coach.
  - **Its last line** imports `@~/.config/local-overrides/CLAUDE.md`, for
    client-specific instructions.
- **Settings** (H2). `claude:settings` generates `~/.claude/settings.json`,
  using Setup A's approach from `~/repos/dotfiles/make.sh` (about lines
  195–280):
  - It deep-merges two files:
    - `claude/settings.json`, which is portable: model, theme,
      `JJ_EDITOR=false`, voice, permissions and hooks, with attribution
      turned off for commits and PRs (You-3). Check Claude Code's current
      name for that setting. Setup B's `includeCoAuthoredBy: false` is the
      older one.
    - `~/.config/local-overrides/claude-settings.json`, which belongs to this
      machine: the work plugins, private marketplaces, and the work context
      for auto mode.
  - If Claude changed the live file since the last merge, it lists the keys
    that differ instead of overwriting.
  - Claude in VS Code's panel reads the same file, which is why Setup B's
    wrapper approach was skipped (H3).
- **Skills** (E8, H4).
  - `jj`, `pr-review`, `review-branches` and `prune-merged-worktrees` move
    into `claude/skills/` and are linked one by one. The `jj` skill also
    gets the branch-folder rule from 8.7.
  - **`worker-supervisor` goes in the local folder (my call).** Its files
    name the remote box, its account, service paths and ports, and the fact
    that the box holds PHI. It's the only one of the five with work details.
    So the whole skill moves to `~/.config/local-overrides/skills/`, and
    `local:init` links it into `~/.claude/skills/`. It isn't versioned, but it
    moves to a new Mac with the folder. Today it's untracked too.
  - The local copy of `writing-style` gets compared with the plugin. If
    they match, the local copy goes, with Phil's OK (E9).
- **Skill ports** (E10). `worker-supervisor` and `review-branches` open
  iTerm2 tabs with `osascript` today. They move to tmux, using a tmux window,
  or a `wt` session per branch (my call). `worker-supervisor` is ported where
  it now lives, in the local folder. kitty remote control is only for a skill
  that truly needs a new kitty tab.
- **Hooks** (H5). Setup A's three tmux scripts:
  - flag the window when Claude needs input
  - flag it when Claude finishes a turn while Phil isn't looking (after 3
    seconds)
  - clear it when he types a prompt or selects the window

  The scripts do nothing outside tmux. Phil's iTerm2 `cc-status` hooks stay
  alongside them until he stops using iTerm2.
- **Permissions** (H6).
  - Claude can't read or edit these files:
    - `.env*`
    - any `mise.local.toml`
    - `~/.config/mise/config.local.toml`
    - its real file, `~/.config/local-overrides/mise.toml`
    - `~/.secrets.zsh`, until it's gone
  - Claude can't run commands that print secrets: `mise env`, `mise set`
    with no arguments, and `gh auth token`.
  - *My call:* the deny list covers only the files that hold secret values,
    not the whole local folder. The other local files hold client details
    but no secrets, and Claude needs to help edit them.
- **Lab.** Fullscreen mode and push notifications are decided in the lab
  (H10).
- **Known limit (my call).** Inside a project, mise puts that project's keys
  into the environment, so any process started there inherits them,
  including Claude and the commands it runs. That's how the app gets its
  keys. A global key is in every environment the same way.
  - The deny rules stop Claude reading the files, and CLAUDE.md tells it
    never to print environment values. But a command like `env` would still
    show them.
  - This is still much narrower than today, where every shell has all five
    keys.
  - A stricter option is Later: start Claude with the keys removed from its
    environment.

### 8.11 Secrets (mise)

- **`mise run secret:add NAME`**, run inside a repo:
  - asks for the value without echoing it
  - writes it to that repo's `mise.local.toml` with `redact = true`, creating
    the file if needed
  - runs `mise trust` on the file. mise refuses an untrusted local file and
    fails every command in that folder until it's trusted.
  - checks `git check-ignore`, which the global ignore covers, and warns if
    the file isn't ignored
  - prints only the name

  The value never appears in a command line, the shell history or any
  output. `--global` writes to the local folder's `mise.toml` instead.
- **`secret:ls`** lists names only. **`secret:rm NAME`** removes one.
- **Masking.** Checked on this Mac: `redact = true` shows the value as
  `[redacted]` in `mise run` output.
- **Moving the five keys** out of `~/.secrets.zsh` (A26):
  - Phil says what uses each key, by name. Claude sees only the names. Each
    key gets one of three homes:
    1. **Used by commands in one project:** that repo's `mise.local.toml`.
    2. **Also used by VS Code runs started outside its terminal,** such as
       debug or test runs: the same file, made visible to VS Code too. Those
       runs don't go through mise. Today VS Code picks these keys up from
       `~/.secrets.zsh`. The builder picks the mechanism, for example the
       env file the repo already loads.
    3. **Used outside any project,** for example by an MCP server or a
       command run anywhere: `--global`. This is the accepted exception.
  - Phil moves each value himself, with `secret:add`, or with a one-off
    helper that reads the file and writes the names he picks without
    printing values.
  - He decides whether the previous client's package-index login is deleted.
  - When the file is empty, its `source` line and the file both go.
- **What a new Mac gets.** Copying the local folder brings the global keys
  along. Per-project keys stay in each repo, so a new Mac gets them through
  `secret:add` again, until encrypted keys (A27) arrive.

### 8.12 The local folder

`~/.config/local-overrides/` is untracked and lives outside the repo (A20).

| File | Read by | Takes effect |
|---|---|---|
| `zshrc` | the last line of `~/.zshrc` | every new shell |
| `gitconfig` | the last `[include]` in the git config | every git command |
| `jj.toml` | the link `~/.config/jj/conf.d/local.toml` | every jj command |
| `ssh_config` | the `Include` in `~/.ssh/config` | every ssh connection |
| `tmux.conf` | the last line of tmux.conf, after the plugins | tmux start, or `prefix r` |
| `claude-settings.json` | the `claude:settings` merge | when that task runs |
| `CLAUDE.md` | the `@` import at the end of `~/.claude/CLAUDE.md` | every Claude session |
| `mise.toml` | the link `~/.config/mise/config.local.toml` | every mise command |
| `skills/<name>/` | linked one by one into `~/.claude/skills/` by `local:init` | every Claude session |

- **Templates.** `local-overrides.example/` has a template for each file,
  every line commented, with placeholders instead of real values (A21).
- **`mise run local`** (A22) proves each file is in effect. If a check
  fails, it names the file.
  - **git and jj:** where the email comes from.
  - **zsh and tmux:** the marker each sets.
  - **ssh:** a host from the local file resolves, checked with `ssh -G`.
  - **Claude:** whether `claude-settings.json` is newer than the last merge.
  - **mise:** whether `mise config ls` shows the local file.
  - **Strays:** a warning about local config outside the folder (8.9).
- **Moving to a new Mac.** Copy this one folder. ssh keys are made fresh on
  each Mac.

### 8.13 The help layer

- **The cheat sheet** (J1). `KEYS.md` covers every layer: kitty, tmux,
  shell, yazi and micro, Claude, and VS Code.
  - A short "Learning now" list of 5–8 keys sits at the top.
  - Every custom binding is listed. Defaults Phil is learning can be listed
    too.
- **The popup** (J2). `prefix ?` shows the cheat sheet, rendered by glow,
  in a tmux popup, and `q` closes it. It exists from phase 2, so help is
  there during the lab.
- **The menu** (J3, D31). A tmux `display-menu` lists Phil's actions, each
  with its key:
  - split right, split down
  - zoom
  - new window, switch session
  - help, reload, and tmux's own key list
- **The tip at shell start** (J4). One line from "Learning now". It replaces
  the `utilbox` reminder (B17).
- **`keys`** (J5). fzf over the cheat sheet, also as `mise run keys`. For
  example, "split down" finds the key.
- **`keys:check`** (J6). It compares `KEYS.md` with:
  - tmux's live bindings (`tmux list-keys`)
  - kitty.conf's `map` lines
  - VS Code's `keybindings.json`
  - yazi's keymap and micro's bindings

  It fails on a listed key that isn't bound, and on a custom binding that
  isn't listed. `doctor` runs it.
- **The learning log** (J7). `LEARNING.md` is a dated log of what felt
  awkward, what got swapped, and what moved off "Learning now".
- **The coach** (J8). It's a skill in `claude/skills/`, and it only acts when
  Phil asks, for example "how do I…", "this key is awkward", or "teach me to
  change the layout". It:
  - answers from the cheat sheet
  - logs to the learning log
  - suggests a replacement for an awkward key
  - when a key changes, updates the config and the cheat sheet together and
    runs `keys:check`
  - reads Phil's pane with `tmux capture-pane` only when he asks it to look,
    which needs the sandbox off. The approval prompt doubles as his OK.

  Nothing runs in the background.
- **Config lessons** (J10). The coach walks Phil through changing a config
  himself, then checks the result with him. The first lesson is the layout
  file, for example changing `58%` to `50%`, or adding a pane.

### 8.14 How the build session works

This is the framework for building it with Claude, and for learning keys while
Phil drives.

**The setup.**

- Claude runs in one pane, and Phil drives in another.
- Until phase 2 that's VS Code's terminal or iTerm2. From phase 2 on it's
  kitty and tmux (K8).

**Rules for the building Claude:**

1. **One phase at a time, in order.** Open each phase with a few lines on what
   it adds and what Phil can do at the end.
2. **Explain while working.** Say what each file is for in plain words. Every
   config line gets a comment.
3. **Phil runs the commands the sandbox blocks,** or that run something for
   the first time. Those include `install`, `brew bundle`, `wt`, tmux
   commands and anything that writes into `~/.claude`. Claude gives the exact
   command, and Phil runs it in his pane, or with `!` in Claude's prompt.
4. **Dry run first.** Every install shows `--dry-run` before it runs (K4).
5. **Read Phil's pane only when he asks** ("look at my pane").
6. **Secrets.** Claude never asks for, reads or prints a value. Phil types
   values into `secret:add`.
7. **The keybinding lab** (K5). For each Lab row:
   - Claude sets up the candidate key.
   - Phil uses it for a few minutes on real work, then keeps it or swaps it.
   - The result goes in the decision record, `KEYS.md` and the learning log.
   - Later swaps go through the coach.
8. **Every phase ends the same way:**
   - Phil tries what was added.
   - The work check runs (section 4).
   - `mise run doctor` passes.
   - The decision record's Decision column and `docs/setup/progress.md` get
     updated.
   - There's a jj commit with a clear description and no attribution line
     (You-3).
9. **One question at a time.** When something's unclear, ask one question,
   with a recommendation.
10. **When the context gets full,** update `progress.md`. A new session
    starts from `kickoff.md` and picks up from there (K7).

### 8.15 Phases

Each phase ends with something Phil uses that same day (K1).

1. **Capture.** No behavior change.
   - Build the repo skeleton: `mise.toml`, the repo's CLAUDE.md with the
     dependency table, and the README bootstrap.
   - Build the tasks `install`, `local:init`, `local`, `brew:audit`,
     `capture`, and a first `doctor`.
   - Move today's zshrc and zprofile in, split into topic files. The
     client-specific lines go to the local `zshrc`.
   - Move in today's tmux config, VS Code settings, keybindings and extension
     list, jj config and global ignore. Four skills go into the repo, and
     `worker-supervisor` goes into the local folder (8.10).
   - Move the git and jj identity into the local folder.
   - Write the Brewfile from this Mac with `brew bundle dump`. Also record
     the global npm packages and uv tools.
   - Phil runs `install --dry-run`, reads it, then `install --force` (which
     keeps `.bak` copies).
   - Phase 1 ends here: the work check passes, and so do `doctor` and
     `local`.
2. **Terminal and the keybinding lab.**
   - Set up kitty: font, theme, `shift+enter`, the `cmd` keys, and the ssh
     fix, tested against the remote box.
   - Move tmux to the new path with the D rows and the plugins, and retire
     `~/.tmux.conf`.
   - Start tmux automatically in kitty.
   - Write the first `KEYS.md` and the `prefix ?` popup.
   - **Phil switches into kitty and tmux here.**
   - The lab decides: D1 (prefix), D4 (pane moves), D7 (windows), D30 and C6
     (kitty keys and who owns splits), B9 (new session or attach), and F9
     and F10 (VS Code's `cmd+k` and the shared split keys). It also picks the
     key that opens the menu.
3. **Branch sessions and the editor pane.**
   - Shell: fzf, zoxide, the `claude` resume function and its typo aliases,
     and window naming.
   - Tools: mise global config (node, bun), Homebrew git, the git defaults,
     delta, and the VS Code merge tool.
   - Files: yazi, micro, glow, and `EDITOR=micro`.
   - Sessions: the tmuxinator layout, `wt`, and `claude -w`.
   - First config lesson: the layout file.
   - Ends with Phil running `wt new` and `wt open` on a real branch, reading a
     Claude diff in delta, and editing a file from yazi.
4. **Claude Code.**
   - Global CLAUDE.md, generated settings and the deny rules.
   - Linked skills, the 🔴 hooks, and the skill ports off iTerm2.
   - The `writing-style` check, and the H10 lab.
   - Ends with a 🔴 showing on a waiting Claude, and `review-branches`
     opening tmux sessions.
5. **Secrets.**
   - Build `secret:add`, `secret:ls` and `secret:rm`, and the global keys
     file.
   - Move the five keys, then remove `~/.secrets.zsh`.
   - Ends with a canary check (8.16), the work check, and a check of anything
     in VS Code that used one of the keys.
6. **Help layer and coach.**
   - `keys`, `keys:check` (added to `doctor`), the tip at shell start, the
     menu, the learning log and the coach skill.
   - Ends with Phil asking the coach something real.
7. **Wrap-up.**
   - Do the removals Phil approved: nvm, `wd`, direnv, and `cc-status` if
     iTerm2 is retired. Offer Homebrew's node and bun as an optional
     cleanup.
   - `doctor` comes back clean.
   - Run the from-scratch check (K9), then the navigation check (K10).

### 8.16 How we know it works

- **Every phase** ends with the routine in 8.14.
- **`doctor` comes back clean.** It checks:
  - every manifest row is in place, and every link is still a link
  - the Brewfile matches what's installed, in both directions
  - the VS Code extensions match the list
  - the mise globals are installed
  - `local` passes
  - the generated Claude settings are current
  - `keys:check` passes
  - **leaks (my call):** no tracked file contains a host, email address,
    account number or work name (of a person, helper or service) that
    appears in the local folder
- **Secrets canary.** In a scratch repo, `secret:add DOTFILES_CANARY`. Then:
  - a new shell outside that repo doesn't have the variable
  - a shell inside it does
  - `mise run` output shows `[redacted]`
  - Claude, asked to read the file, is denied
- **The work check** from section 4, after every phase.
- **From scratch** (K9). `mise run setup --dry-run`, with `HOME` set to an
  empty temporary folder, lists every change it would make and fails on
  nothing. If Phil's IT allows a spare macOS account, the real setup runs
  there too.
- **Navigation check** (K10). Phil does each of these once, without
  prompting:
  - opens a branch session
  - moves between Claude and the files
  - switches to the shell window and back
  - zooms a pane
  - jumps to another branch's session
  - opens help

## 9. The three things Phil asked for

| He asked for | Where it lives |
|---|---|
| A way to work with a Claude instance through all the requirements from this brainstorm | The decision record, this design, the build plan, and the build-session rules (8.14). The building Claude works through the phases and records each outcome in the record's Decision column. The same method (list the features, decide row by row, write the design, have a reviewer check it, then plan) carries over to the next project. |
| A way to learn keybindings with Claude while he drives and gives feedback | The keybinding lab (8.14, rule 7), the help layer (8.13), and the coach on request. Phil drives in his pane, and Claude reads it only when he asks. |
| A prompt to give another Claude instance, which then builds it all with him | `docs/setup/kickoff.md` (the prompt), the plan in `docs/superpowers/plans/`, and `docs/setup/progress.md` (where it picks up). The prompt tells a fresh Claude to read the design, the plan, the decision record and the progress file, then run the next phase under the rules in 8.14. |

## 10. Left to the builder

- The topic files' names and order.
- The manifest's field separator. It must handle spaces in paths.
- Font and theme candidates, two or three of each to show Phil.
- How much of Setup A's 560-line `wt` to keep. Branch names for new worktrees
  should work with Claude Code's, so both kinds show up. Phil's jj bookmarks
  use a `phil-` prefix, so ask him in phase 3 whether `wt` branches use it.
- The format of `KEYS.md`, and how `keys:check` reads each config.
- How `secret:add` writes TOML safely, and whether the move uses a helper or
  `secret:add` per key.
- How the leak check finds hosts, emails, account numbers and work names in
  the local folder. Some helper names, like `utilbox` and `claude-login`,
  appear in this design on purpose, so it needs a way to allow those.
- kitty remote-control setup, if a skill needs it.
- The exact mise version pins, matching today's node and bun.
- The coach skill's name and wording.
- The oh-my-zsh installer flags.
- The order of steps within a phase.

## 11. Calls I made (for Phil to check)

The most important first. Calls 1, 2, 5 and 17 came out of the reviewer's
read of this design.

1. **Branch sessions use git, not jj.** jj can't see a branch folder's edits,
   so Phil's `jj` skill gets a rule to use git there (8.7).
2. **`worker-supervisor` lives in the local folder,** because it's full of
   details about the remote box (8.10).
3. **The deny list** covers only the files that hold secret values, not the
   whole local folder (8.10).
4. **Known limit.** A project's keys are in the environment of everything
   started in that project, and a global key is in every environment, Claude
   included. The stricter option is Later (8.10).
5. **Each key gets one of three homes** in phase 5, depending on what uses it
   (8.11).
6. **Phases.** There are seven, and the cheat sheet and popup come in phase 2
   rather than with the rest of the help layer, so help exists during the
   lab.
7. **Runtimes.** mise takes over node and bun at today's versions. Homebrew's
   copies stay until Phil OKs removing them (8.4).
8. **`each` mode** for any app folder the app writes into, so plugins never
   land in the repo (8.2).
9. **A `jj.toml`** in the local folder, because jj has its own email setting
   (8.9).
10. **`.claude/worktrees/`** added to the global ignore, so `git status`
    stays clean (8.7).
11. **`~/.gitconfig` is retired** once its name and email move, because it
    would otherwise win over the local file (section 5).
12. **The iTerm2-based skills move to tmux windows or sessions,** not kitty
    tabs (8.10).
13. **`prefix ?` replaces tmux's built-in key list,** which moves into the
    menu (8.6).
14. **`mise run local` warns about strays.** It flags local config found
    outside the folder, such as what the client-onboarding skill writes
    (8.9).
15. **`doctor` includes a leak check** for client details in tracked files
    (8.16).
16. **VS Code:** only the default profile is tracked (8.8).
17. **The second remote-box helper's name** was taken out of the brainstorm
    files. It may name a person or a service, and either way it's a work
    detail.
18. **"Drop it" covers PR descriptions too,** not only commits, matching
    Setup A and Setup B (section 7).
