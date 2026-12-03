# Dotfiles synthesis: Setup A's repo, Setup B's repo, and your Mac today

Written 2026-12-02 during brainstorming. This is reference material for the
feature inventory (`02-feature-inventory.md`) and for the design doc that
comes after it. It names no hosts, accounts, people or secret values, so it is
safe to commit even if this repo is public.

## 1. The short version

**Setup A's repo** (`~/repos/setup-a-dotfiles`) rebuilds a whole machine. One bash
script, `make.sh`, links every config into place and installs everything from
two lists: a `Brewfile` and a global mise config. It also carries his whole
way of working in the terminal: kitty, then tmux, then a tmuxinator layout per
branch (claude / nvim / shell), all tied together by `wt`, which pairs each
git worktree with its own tmux session. Claude Code is wired into tmux, so a
window gets a 🔴 when its Claude is waiting on him.

**Setup B's repo** (`~/repos/dotf/dotfiles`) is a clean installer. Every action
is a mise task (`mise run install`), driven by a small manifest that says
which repo file links to which home path. It installs no packages; it only
places configs. Its strengths are the install mechanism, a well-commented
`tmux.conf`, and a few Claude helpers (a launcher script, a transcript
viewer, a skill that answers another session's prompts).

**Your Mac** was set up by hand, partly with Claude, after a laptop migration
in July. It works, but much of it depends on iTerm2 (your Claude hooks, your
tmux autostart and two of your skills), it has overlapping version managers,
and nothing records what is installed.

**Your repo should be:** Setup B's skeleton (mise tasks plus a manifest), carrying
Setup A's contents (Brewfile, mise globals, layouts, `wt`, Claude hooks), all of
your current setup, and a learning layer that neither of them has.

A note on "unified through mise": Setup B uses mise only as a **task runner**.
Setup A uses mise as a **runtime manager** (node, python, ruby, and CLIs from
npm and pipx) but runs his installs from a bash script. Your repo would do
both: mise tasks run everything, and mise also manages the runtimes.

## 2. Setup A's repo

### What's where

```
make.sh            the installer (bash); safe to re-run
Brewfile           every Homebrew formula and cask; linked to ~/.Brewfile
config/            each subfolder is linked into ~/.config/<name>; ~/.config itself stays a real folder
  mise/config.toml   global runtimes (node lts, python, ruby) + CLIs from npm, pipx, gem
  kitty/kitty.conf   only the settings that differ from kitty's defaults
  tmux/              tmux.conf + two small scripts for the 🔴 attention marker
  tmuxinator/        default.yml: the 3-window layout
  nvim/              init.lua (lazy.nvim, LSPs, file tree, fuzzy finder) + lazy-lock.json
  claude/hooks/      three hook scripts that flag and clear tmux windows
claude/            CLAUDE.md, settings.json, keybindings.json, skills/ (pieces linked into ~/.claude)
zsh/               *.zsh files sourced by zshrc: worktree.zsh (wt), brew-audit.zsh, difftool.zsh
zshrc gitconfig irbrc psqlrc        top-level files, linked to ~/.<name>
gitconfig_darwin gitconfig_linux    per-OS git fragment, chosen at install time
```

### How the install works (`./make.sh`)

In this order (the order matters):

1. Install oh-my-zsh if it's missing. This has to come first, because its
   installer replaces `~/.zshrc`, even when that is a symlink.
2. Link every tracked top-level file to `~/.<name>`. A real file in the way
   is moved to `~/dotfiles_backup` first.
3. Delete dangling links that point into the repo (left behind by files
   deleted from the repo).
4. Link each tracked `config/<dir>` into the real `~/.config`.
5. Pick the per-OS git fragment.
6. Link `claude/CLAUDE.md` and `claude/keybindings.json` into the real
   `~/.claude`, and each `claude/skills/<name>` into `~/.claude/skills/`.
7. Create the common folders (`~/Dev` and the worktree folder).
8. `brew bundle --global`, only if something is missing.
9. `mise install` for the global runtimes and CLIs.
10. Install Claude Code with its own installer (not Homebrew, because it
    updates itself).
11. Generate `~/.claude/settings.json` (see below).
12. Run `brew-audit`, which lists what's installed but missing from the
    Brewfile.

Only tracked files get linked, so a scratch file in the repo never ends up in
`~`.

### Where a new dependency goes

Setup A's rule is "nothing gets installed by hand". The home for a new thing
depends on how it updates itself:

| It is… | It goes in… |
|---|---|
| node, python, ruby | `config/mise/config.toml`, via `mise use -g` |
| a CLI from npm, pipx or gem | the same mise file, even when brew has it, so a repo can pin its own version |
| a language only some repos use (go, java…) | that repo's own `mise.toml` |
| any other program or app | `Brewfile` |
| something with its own updater (Claude Code) | a step in the installer |
| something that installs itself (tmux plugins, nvim plugins) | nowhere; commit nvim's lockfile |
| a secret | nowhere tracked, and not exported into every shell |
| anything machine-specific | the local override files |

### The terminal stack

- **kitty** is the window. Its config sends a special key code for
  `shift+enter`, so Claude Code running inside tmux sees "new line" instead
  of "submit".
- **tmux** starts by itself in every kitty window (oh-my-zsh's tmux plugin)
  and attaches to the running server. The prefix is `Ctrl-a`. `prefix |` and
  `prefix -` split the pane. Windows are numbered from 1. `prefix s` opens a
  session picker with number keys, and `prefix X` kills a session safely.
- **tmux survives reboots.** The resurrect and continuum plugins save every
  15 minutes and restore on the next start, re-running `claude --continue` in
  panes that had Claude.
- **tmuxinator's** `default.yml` opens three windows in the current folder:
  `ai: claude`, `editor: nvim` and `zsh`. The first time a project starts, it
  runs `mise install`, then `mise run setup` if the repo has that task.
- **`wt`** (`zsh/worktree.zsh`, 560 lines) ties it together.
  - `wt new feat/x` creates a worktree off the default branch, starts the
    layout as its own tmux session, and switches to it.
  - `wt open` jumps back to one, matching fuzzily through fzf.
  - `wt close` removes the worktree, the branch and the session.
  - `wt prune` cleans up every branch whose PR has merged.
  - `wt layout` gives a repo its own layout.
  - Tab completion works throughout.
- **`claude` resumes.** Plain `claude` runs `claude --continue`, which
  continues the last conversation in the current folder, or starts a new
  one if there isn't any. Each worktree is its own folder, so each branch
  gets its own conversation to resume. `claude --new` forces a fresh one.

### Claude Code integration

- `claude/CLAUDE.md` is linked to `~/.claude/CLAUDE.md`. It holds his global
  instructions: be concise, no attribution, a warning about his `rm -i` alias.
- `~/.claude/settings.json` is **generated, not linked**, because Claude
  writes to it (`/model`, `/plugin install`, `/config`). `make.sh`
  deep-merges `claude/settings.json` (shared) with an untracked
  `~/.claude/settings.machine.json` (this machine's work plugins and private
  marketplaces). If Claude changed the live file since the last generation,
  it won't overwrite the file. It prints which keys disagree instead.
- **Hooks flag tmux windows.** A window gets a 🔴 prefix when its Claude
  needs input (a permission prompt) or finishes a turn while you aren't
  looking. The status bar lists the sessions with a flagged window.
  Switching to the window, or typing a prompt, clears the flag.
- **Permissions** stop Claude from reading or editing `.env*` and
  `mise.local.toml`.
- **Other settings:** a status line from `ccstatusline`, `tui: fullscreen`,
  `editorMode: vim`, and a full `keybindings.json`.

### Machine-local escape hatches

Each layer has one untracked file, loaded last so it wins:

- `~/.zshrc_local_overrides`
- `~/.gitconfig_local_overrides`
- `~/.config/tmux/local_overrides.conf`
- `~/.config/nvim/local_overrides.lua`
- `~/.claude/settings.machine.json`
- a file `@`-imported from `CLAUDE.md`

Every loader checks that its file exists first, so a machine without these
files works as if the mechanism weren't there.

**When each one is read** (inspected 2026-12-02, at your request):

| File | Read by | Takes effect |
|---|---|---|
| `~/.zshrc_local_overrides` | the last lines of `zshrc` | every new shell |
| `~/.gitconfig_local_overrides` | git's last `[include]` | every git command |
| `~/.config/tmux/local_overrides.conf` | `if-shell … source-file` in `tmux.conf` | tmux start or reload |
| `~/.config/nvim/local_overrides.lua` | `dofile` at the end of `init.lua` | nvim start |
| `~/.claude/settings.machine.json` | the merge step in `make.sh` | only when the installer runs again |
| `@RTK.md` | an `@` import in `CLAUDE.md` | every Claude session |

Catches:

- **A missing or misnamed file is skipped silently.** That's what lets a
  fresh machine work, but it also means a typo in a filename fails with no
  message.
- **The tmux file loads before the plugin block,** so plugin defaults
  (tmux-sensible's, for example) can undo what it sets. Setup A's README
  documents this.
- **The Claude file isn't read at runtime.** Claude Code has no user-level
  overlay file, so the machine settings only apply after `make.sh` merges
  them into `~/.claude/settings.json`.
- **Secrets are explicitly not allowed in any of these.** Anything exported
  from a zsh file reaches every program you start, Claude and everything it
  runs included. Setup A's secrets live per project in an untracked
  `mise.local.toml`, which mise loads only inside that repo, and his Claude
  settings deny reading those files (and `mise env`, which would print them).
  Your main work repo does the same thing with a `.env` file that mise loads.

### Caveats for you

- His font, PragmataPro, is paid. Without it, kitty falls back to Menlo.
- His editor window is full neovim, set up for someone who already knows vim.
- Supporting Linux adds branches you don't need.

## 3. Setup B's repo

### What's where

```
mise.toml          one setting: tasks live in tasks/
tasks/install      THE installer: a manifest + link logic (bash), run as `mise run install`
tmux.conf          heavily commented; see below
kitty/             kitty.conf (kitty's full default file plus his edits) + light/dark theme files
starship.toml      prompt (git status and the jj change id)
jjconfig.toml      jj: bookmark prefix, immutable-heads revset, sign on push
gitconfig gitignore_global bashrc ssh_config …
claude/settings.json  portable Claude prefs, passed with --settings (never linked)
claude/skills/     jj, pr-review, drinky-bird (each linked into ~/.claude/skills)
scripts/           linked into ~/bin: claude (wrapper), claude-sudo, copy, paste, rtssh
tmux-open-transcript   tmux helper: show the Claude transcript for this pane
lock-app/          builds a "Lock" app you can open from Spotlight
```

### How the install works (`mise run install`)

`tasks/install` starts with a manifest, one row per file:

```
link gitconfig        .config/git/config
each claude/skills    .claude/skills
seed ssh_config       .ssh/config
```

- **link** makes `~/<dst>` a symlink to the repo file. A stale link is
  repointed. A real file in the way is left alone and reported as `SKIP`,
  unless you pass `--force`, which first moves it to `<file>.bak`.
- **each** links a folder's children one at a time. The folder in `~` stays
  real, so it can also hold things only this machine has (he uses this for
  skills and kitty). Links to entries deleted from the repo are removed.
- **seed** copies the file once if it's missing. After that it's yours to edit
  (he uses this for the ssh config).
- **`--dry-run`** shows every change first. The task's flags are declared in
  `#USAGE` comment headers, so `mise tasks` documents them for you.

His repo rule (from his CLAUDE.md): new automation means a new script in
`tasks/` with `#MISE` / `#USAGE` headers. No Makefile, no loose scripts.

What it **doesn't** do is install packages. There's no Brewfile and no global
mise tool list.

### His tmux.conf, by purpose

This is the part worth learning from.

- **Prefix** is `Ctrl-Space`. `prefix Space` jumps to the last window.
- **Terminal features.** It tells tmux what kitty supports: clickable links,
  flicker-free redraw, extended keys (so `shift+enter` gets through), curly
  underlines, cursor shape. `escape-time 0` makes Esc instant in vim, and
  `focus-events on` is there for nvim.
- **Panes.** `prefix |` and `prefix -` split in the current folder. You can
  move between panes **without the prefix** using `Alt+arrows`, and resize
  with `Alt+Shift+arrows` (hold to repeat). You can mark a pane (`prefix m`),
  then swap with it (`prefix S`) or jump to it (`` prefix ` ``).
- **Windows.** `prefix t` goes to the next window. New windows open in `$HOME`.
- **Copy mode.** vi keys: `v` starts a selection, `y` copies it to the Mac
  clipboard. `/` searches backward as you type, because the cursor usually
  starts at the bottom.
- **Seeing where you are.** Inactive panes get a dimmer background and a
  blue border. The active pane keeps the normal background and gets a bright
  green border. The prefix-highlight plugin shows in the status bar when the
  prefix is armed.
- **Status bar:** host and session, the current folder, the pane number, the
  date and time.
- **Helpers.** `prefix R` opens this pane's whole scrollback in a pager above
  it. `prefix T` opens this pane's Claude transcript.
- **Plugins:** tpm (clones itself), resurrect and continuum (save every
  5 minutes, restore after a crash).

Don't copy it blindly:

- `Alt+h` moves **right** and `Alt+l` moves **left**, the reverse of vim.
  `prefix h` and `prefix l` are reversed the same way.
- `T` is bound twice. The transcript binding wins, so nothing is bound to
  "previous window".
- Two paths are stale: the status bar calls `~/repos/scripts/claude-sudo`,
  and the manifest doesn't link the transcript script.

### Claude Code integration

- `scripts/claude` is the `claude` on PATH. It runs the real binary, adds
  `--settings <repo>/claude/settings.json` (so portable preferences apply
  without linking a file that Claude writes to), sets `JJ_EDITOR=false` (so
  jj can't hang waiting for an editor), and names the tmux window
  `claude:<folder>`.
- The `drinky-bird` skill lets one Claude session watch another session's tmux
  pane (`watch.sh` polls `tmux capture-pane`) and answer its permission
  prompts, within a scope you set. Your `worker-supervisor` skill is a more
  careful version of the same idea.
- `tmux-open-transcript` goes from the pane to its Claude process, to the
  session file, to the transcript, and shows that in a pager.
- `claude-sudo` lets Claude run sudo for a limited time. It's built around
  Linux, so skip it.

## 4. Side by side

| | Setup A | Setup B | You today |
|---|---|---|---|
| Installer | `make.sh` (bash) | `mise run install` (mise task + manifest) | by hand, with Claude |
| Packages tracked | Brewfile + global mise config | none | none |
| Real file in the way | moved to `~/dotfiles_backup` | skipped unless `--force` (then `.bak`) | — |
| Preview changes | no | `--dry-run` | — |
| Shell | zsh + oh-my-zsh (agnoster; git, tmux, vi-mode) | bash + starship + zoxide + atuin | zsh + oh-my-zsh (robbyrussell; 9 plugins) |
| Terminal | kitty | kitty (and alacritty) | iTerm2; kitty installed today, default config |
| tmux prefix | `Ctrl-a` | `Ctrl-Space` | `Ctrl-b` (default) |
| tmux start | automatic, attaches to the running session | by hand | automatic in iTerm2 only, new session per window |
| Layouts | tmuxinator + `wt` | none | none |
| Worktrees | `~/Dev/.worktrees/<repo>/<branch>` | jj | Claude's `.claude/worktrees/<name>` (37 in your main work repo) |
| Editor | neovim (full config) | vim | VS Code |
| Claude settings | generated by merging shared + machine | `--settings` from a wrapper | one hand-edited file |
| Claude hooks | tmux 🔴 attention flags | none | iTerm2's `cc-status` on every event |
| Skills | linked one by one | linked one by one | six of yours, copied by hand |
| Local overrides | six untracked files | three | `~/.secrets.zsh` |

## 5. From a fresh Mac to a working terminal

The whole chain, combining both repos:

1. **Xcode Command Line Tools and Homebrew.** One curl command; Homebrew
   installs the Command Line Tools for you. Put `brew shellenv` in
   `~/.zprofile`.
2. **mise.** `brew install mise`.
3. **The repo.** A new Mac has no GitHub SSH key yet. Either `gh auth login`
   and clone over HTTPS, or create the key first (your `git-client-onboarding`
   skill does this).
4. **`mise run setup`**, which runs these in order:
   1. install oh-my-zsh (before linking, or it overwrites the `~/.zshrc` link)
   2. link configs from the manifest (dry-run first)
   3. `brew bundle` from the Brewfile
   4. `mise install` for the global runtimes and CLIs
   5. install Claude Code with its own installer
   6. generate `~/.claude/settings.json`
   7. install VS Code extensions from the list
   8. report drift: installed-but-untracked packages, missing links
5. **Open kitty.** zsh starts, then tmux, and tpm clones itself and its
   plugins.
6. **What a script can't do:** sign in to 1Password, `gh auth login`, log in to
   `claude` (and your AWS SSO for Bedrock), set this client's git identity,
   put secrets in place, answer macOS privacy prompts, and install a paid
   font if you choose one.

Two terminal details that bite along the way:

- **`shift+enter` in Claude.** kitty has to send a special key code for it,
  and tmux has to pass that code through (`extended-keys`). If either one is
  missing, `shift+enter` submits the prompt instead of adding a line. Both
  repos handle this.
- **ssh from kitty.** kitty sets `TERM=xterm-kitty`, which remote machines
  often don't recognize. ssh sessions can then show garbled output or an
  "unknown terminal type" error. The usual fixes are kitty's ssh helper or
  forcing `TERM=xterm-256color` for ssh. Test this against your remote box
  early.

## 6. Your Mac today

**Shell.** oh-my-zsh with the robbyrussell theme and the plugins
`wd git gh uv node nvm npm pip direnv`. `~/.zprofile` loads Homebrew.
`~/.zshrc` adds these, in order:

- `~/.local/bin` and every uv-managed Python on PATH
- nvm and bun
- an `activate` alias for venvs and a `code` function
- your remote-work helpers (`utilbox` and a second tunnel helper)
- AWS SSO helpers for Claude on Bedrock (`claude-sso`, `claude-login`)
- Java 17 and a cache-folder variable
- `mise activate`
- a startup reminder for the remote-work helpers
- tmux autostart

**What you actually type**, from the top of `~/.zsh_history`: `cd` 758,
`claude` 505, `git` 374, `ls` 240, `code` 146, `mise` 129, `utilbox` 102,
the second remote-box helper 26. Also `cladue` 9 times and `laude` twice. `wd` never
shows up. `vimtutor` shows up once.

**Terminal.** iTerm2 is home. kitty was installed today, and its config is
still the untouched default.

**tmux** is version 3.8, configured at the old path `~/.tmux.conf`. The config
has:

- passthrough, so images display
- pane titles forwarded to the terminal
- careful mouse bindings: drag, double-click and triple-click all copy to the
  Mac clipboard and keep the highlight

The prefix is still the default `Ctrl-b`, and there are no plugins. zshrc
starts a new tmux session in each new iTerm2 window, in the folder you were
last in. Right now you're running Claude inside tmux, inside VS Code's
terminal.

**Runtimes overlap:**

- node comes from Homebrew (v26). nvm also loads on every shell start, but it
  has no node versions installed.
- bun comes from a Homebrew tap.
- Python comes from uv, and every uv Python is added to PATH.
- mise is installed but has no global config. You use it per project: your
  main work repo pins python, uv and helm, and has about 60 mise tasks.
- Homebrew has two Javas.

**Homebrew** has no Brewfile yet.

- Formulae: awscli, azure-cli, colima, direnv, docker-compose, dvc, gh, helm,
  jj, jless, jq, just, mise, node, nvm, openjdk, openjdk@17, bun, pnpm,
  poppler, redis, tmux, tree, wget.
- Casks: intellij-idea-ce, iterm2, kitty, visual-studio-code.

**Missing compared with Setup A's basics:** Homebrew git (you're using Apple's),
fzf, ripgrep (Claude bundles its own; your shell doesn't have one), fd,
neovim, tmuxinator, zoxide, and a Nerd Font.

**VS Code.** The default profile has font size 20, the "Default High Contrast"
theme, accessibility mode on, sounds off, Copilot off, and Claude Code in the
panel through the terminal. Your keybindings: `cmd+l`, `cmd+k` and `cmd+o`
split the editor right, left and up, and `shift+enter` in the terminal sends
a newline for Claude. 44 extensions. A second profile
(for work) is a near copy with a different theme. Settings
Sync is not in use.

**Claude Code.**

- There's no global `CLAUDE.md` and no keybindings file.
- `settings.json` mixes portable preferences (model, theme, `JJ_EDITOR=false`,
  voice) with this machine's work setup (53 plugins from your company
  marketplace, and work context for auto mode).
- Every hook event calls iTerm2's `cc-status`.
- `settings.local.json` holds one-off permissions left over from the migration.

**Skills.**

- Yours, copied by hand:
  - `jj` (adapted from Setup B's)
  - `pr-review` (Setup B's, unchanged)
  - `review-branches`
  - `worker-supervisor`
  - `prune-merged-worktrees`
  - `writing-style` (also installed as a plugin)
- Installed by tools, so leave them alone: `cpi-grading`, `fleet`,
  `emudhra-ca-remediation`, `synced/`.

**Git and jj.**

- `~/.gitconfig` holds only your name and email (a client identity).
- The global gitignore covers `.claude/settings.local.json` and `.cc-writes`.
- Your jj config is adapted from Setup B's, with `phil-` bookmarks.
- This repo and your main work repo both use jj and git together in the same
  folder (a colocated repo).

**Secrets.** `~/.secrets.zsh` exports five values (API keys and package-index
credentials) into every shell. So every Claude session, and every command it
runs, can see them. (I read only the variable names, not the values.)

### What will bite during the move

1. **Things built for iTerm2.** Your Claude hooks, your tmux autostart and the
   iTerm2 tabs that `worker-supervisor` and `review-branches` open all need
   kitty versions. kitty has a remote-control feature for opening tabs.
2. **37 worktrees** in your main work repo. `wt` should use the same folder
   so it sees them, and its prune will have work to do.
3. **Version managers.** nvm and Homebrew's node are both on PATH next to
   mise. Moving node, bun and Java under mise is the one change here that
   isn't purely additive. Since nvm has no node versions, removing it costs
   nothing.
4. **`cmd+k` in VS Code.** Binding it on its own to "split left" blocks every
   `cmd+k …` chord, such as keyboard shortcuts (`cmd+k cmd+s`), zen mode
   (`cmd+k z`) and the theme picker (`cmd+k cmd+t`).
5. **Work details in files you'd track.** Your zshrc names internal hosts, an
   AWS account and a colleague. If this repo is public, those need to stay in
   an untracked layer.
6. **Claude's settings can't be a symlink.** Claude Code rewrites
   `~/.claude/settings.json`, so the file has to be generated or layered,
   never linked. Both coworkers learned this the hard way.

## 7. What neither repo has that you asked for

- **A learning layer.** Neither has a cheat sheet, a help popup or a way to
  practice. Both assume you already know the keys.
- **VS Code under version control.** Neither tracks VS Code.
- **A terminal home for document-heavy work.** Setup A's answer is neovim and
  Setup B's is vim. Neither gives you a file tree and rendered markdown without
  learning vim first.
- **Your one real precedent** is the startup reminder your zshrc prints for
  `utilbox` "until the muscle memory sticks". The help system is that same
  idea, made general.

## 8. Facts checked on this Mac (for whoever builds it)

Tested 2026-12-02 against mise 2026.8.5 and tmux 3.8, in a throwaway folder.

- **mise reads these global files:** `~/.config/mise/config.toml`,
  `~/.config/mise/config.local.toml` and `~/.config/mise/conf.d/*.toml`. So an
  untracked `config.local.toml` can sit beside the tracked `config.toml`, as
  long as `~/.config/mise` is a real folder (link `config.toml` alone, with
  an `each` row, not the whole folder).
- **A project's `mise.local.toml` is refused until trusted.** mise errors
  ("Config files … are not trusted") on every command in that folder until
  `mise trust <file>` runs. Any task that creates one must trust it.
- **A missing `_.file = "…"` env file is skipped silently**, with no error.
- **`redact = true` works:** `FOO = { value = "…", redact = true }` prints
  as `[redacted]` in `mise run` task output. It replaces the value everywhere
  in mise's output, so a very short value redacts unrelated text too. Output
  from commands run outside mise is not masked.
- **tmux `main-pane-width` accepts a percentage** (`set -g main-pane-width
  58%`), so the side-by-side layout can be sized in plain terms.
- **The GitHub repo is private:** an anonymous `git ls-remote` gets
  "Repository not found".
- **No repo under `~/repos` has an `.envrc`**, so direnv is unused. mise
  already loads your work repo's `.env`.
- **nvm has no node versions installed.** node comes from Homebrew (v26).
- **ripgrep and fzf are not installed.** The `rg` your shell sees in Claude
  sessions is a function from Claude's shell snapshot.
- **This sandbox blocks local servers and backgrounding** (`listen EPERM`,
  `nohup: can't detach`). Anything that serves a local page, like this
  brainstorm's mockup server, has to run outside it, or the user can set
  `sandbox.network.allowLocalBinding: true`.
