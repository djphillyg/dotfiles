# Feature inventory: the decision record

Every feature from Setup A's repo, Setup B's repo and your current Mac, plus new
ones for the learning layer. Each row has my recommendation. The
**Decision** column is yours; we fill it in as we go through the areas
together. Later Claude sessions read this file instead of asking again.

**Rec** means:

- **Yes**: take it as is.
- **Adapt**: take it, changed to fit you (the note says how).
- **Lab**: decide by trying it during the build (mostly keys), not on paper.
- **Later**: worth having, but not in the first pass.
- **Skip**: not for you.
- **You**: a choice only you can make (listed at the bottom).

**From** means: G = Setup A, I = Setup B, Y = yours today, N = new.

## A. The repo and its installer

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| A1 | All automation is mise tasks in `tasks/`, with `#MISE` / `#USAGE` headers so `mise tasks` documents them | I | Yes | Your must-have, and the pattern your work repo already uses (`check:lint`, `app:api`) | Built (Task 1). |
| A2 | A manifest at the top of the install task lists every repo file and its home path | I | Yes | One place to read what goes where | Built (Task 2): the manifest is its own file, `manifest`, at the repo root. |
| A3 | Link modes: `link`; `each` (the folder stays real, its children are linked); `seed` (copied once) | I | Yes | `each` for skills and kitty, `seed` for the ssh config | Built (Task 2). |
| A4 | `--dry-run` shows every change; `--force` moves a real file to `.bak` first | I | Yes | Safer than Setup A's silent backup | Built (Task 2): `--force` moves the file to `~/.local/state/dotfiles/backups/<time>/`, not `.bak`. |
| A5 | Remove dangling links that point into the repo | G, I | Yes | | Built (Task 2). |
| A6 | `~/.config` stays a real folder; only tracked app folders are linked into it | G | Yes | | Built (Task 2). |
| A7 | Only tracked files get linked | G | Yes | Scratch files never end up in `~` | Built (Task 2). |
| A8 | `Brewfile` lists every brew formula and cask (`brew bundle`) | G | Yes | First version dumped from this Mac, so nothing is lost | Built (Task 8): taps, formulae and casks; VS Code extensions stay in `vscode/extensions.txt`. |
| A9 | `brew:audit`: what's installed but not in the Brewfile | G | Yes | Setup A's `brew-audit`, as a task | Built (Task 8): also lists what the Brewfile has that isn't installed; `doctor` runs it. |
| A10 | `capture`: write what you installed by hand back into the repo (Brewfile, VS Code extensions) | N | Yes | The other direction from A9; keeps the repo honest | Built (Task 8). |
| A11 | Global mise config: runtimes, plus CLIs from npm and pipx | G | Yes | You have no global mise config today | Approved with the design, 2026-12-02: node and bun at today's versions; Homebrew's copies stay until you OK removing them (design 8.4) |
| A12 | "Where a new dependency goes" table, in the repo's CLAUDE.md | G | Yes | So Claude puts each new install in the right list | Built (Task 1). |
| A13 | `setup` task: the whole fresh-Mac install, in the right order | G, I | Yes | oh-my-zsh, links, brew, mise, Claude, Claude settings, VS Code, report | |
| A14 | `doctor` task: reports what's missing or has drifted, changes nothing | N | Yes | Run it whenever something feels off | Approved with the design, 2026-12-02: also checks that no client details are in tracked files (design 8.16). Built (Tasks 4 and 8): links, local, leaks, brew and vscode sections. |
| A15 | Three-line bootstrap in the README (Homebrew, mise, clone) | G | Yes | mise can't run before it's installed | Built (Task 1). |
| A16 | One untracked override file per layer (zsh, git, tmux, Claude, ssh) | G, I | Yes | Where per-client and per-machine things go | Built (Task 3): the templates in `local-overrides.example/`. |
| A17 | Repo CLAUDE.md with rules for editing the repo | G, I | Yes | "Install through the tasks, never by hand", and so on | Built (Task 1). |
| A18 | Per-OS files (`gitconfig_darwin` / `_linux`) and Linux branches | G | Skip | Mac only | |
| A19 | `.gitignore` allowlist for `claude/` | G | Skip | Only needed if `claude/` ever holds files that shouldn't be shared | |
| A20 | One folder for every local override, `~/.config/local-overrides/`, with each file named after the repo file it overrides (`zshrc`, `gitconfig`, `ssh_config`, `tmux.conf`, `claude-settings.json`, `CLAUDE.md`) | G, N | Yes | Setup A's six scattered files, gathered in one place. To move a machine, copy one folder | Approved with the design, 2026-12-02: also holds `jj.toml`, `mise.toml` and `skills/` (design 8.12). Built (Task 3). |
| A21 | `local-overrides.example/` in the repo, every line commented; `mise run local:init` copies in any missing file and never overwrites | I, N | Yes | Setup B's `seed` mode. A new client starts from the templates | Built (Task 3). |
| A22 | `mise run local`: lists each override file and proves it's in effect (git shows where `user.email` comes from, zsh and tmux set a marker, Claude's file is flagged when newer than the last merge) | N | Yes | So a misnamed file can't fail silently | Approved with the design, 2026-12-02: also warns about local config outside the folder (design 8.9). Built (Task 3). |
| A23 | The local `tmux.conf` loads last, after the plugins | N | Yes | Fixes Setup A's ordering catch | |
| A24 | `mise run secret:add NAME` (inside a repo): asks for the value without echoing it, writes it to that repo's `mise.local.toml` with `redact = true`, runs `mise trust`, and makes sure git ignores the file. `secret:ls` lists names only; `secret:rm` removes one | N | Yes | Follows from You-5. mise refuses an untrusted file, and redaction masks the value in `mise run` output | Built (Task 21): the value goes to `mise.local.keys.json` (JSON, since mise expands `$` and `{{ }}` in TOML), which `mise.local.toml` loads with `redact = true`; `secret:ls` and `secret:rm` too. |
| A25 | Keys needed everywhere: `~/.config/local-overrides/mise.toml`, linked as `~/.config/mise/config.local.toml` (mise reads that file natively) | N | Yes | Keeps "one folder for local things" true | Built (Task 21): `secret:add --global`, into the local folder's `mise.keys.json`. |
| A26 | Retire `~/.secrets.zsh`: during the build, move each key to the project that uses it; you decide whether the previous client's package-index login is deleted | Y | Yes | Not purely additive: the file goes away once its keys have moved | Waiting on you (Task 22): you type each key in; then the file goes. |
| A27 | Encrypted keys that can live in the repo (sops + age, which mise supports), unlocked by one key kept in 1Password | N | Later | So a replacement Mac gets its keys from git | |

## B. Shell (zsh)

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| B1 | Keep oh-my-zsh | G, Y | Yes | You and Setup A both use it | Built (Task 5). |
| B2 | Keep your plugins `git gh uv node npm pip`; drop `nvm`, `wd` and `direnv` (the plugin and the brew formula) | Y | Adapt | nvm has no node versions installed; `wd` never shows up in your history; no repo of yours has an `.envrc`, and mise loads env itself | |
| B3 | zshrc sources `zsh/*.zsh` from the repo, one file per topic | G | Yes | Your 170-line zshrc becomes small files: paths, claude, tmux, work, aliases | Built (Task 5). |
| B4 | fzf, plus its keys: `Ctrl-R` fuzzy history, `Ctrl-T` find a file, `Alt-C` jump into a folder | G | Yes | `wt` needs fzf anyway, and `Ctrl-R` is the most useful single key here | Built (Task 14). |
| B5 | zoxide: `z conf` jumps to `~/repos/dotfiles` | I | Yes | `cd` is your top command (758 times) | Built (Task 14). |
| B6 | Plain `claude` resumes this folder's last conversation; `claude --new` starts fresh | G | Yes | Your #2 command (505). With one worktree per branch, that's resume per branch | Built (Task 14). |
| B7 | Typo aliases: `cladue`, `laude` → `claude` | Y | Yes | 11 typos in your history | Built (Task 14). |
| B8 | Claude wrapper extras: name the tmux window `claude:<folder>`; `JJ_EDITOR=false` | I | Adapt | Folded into B6. `JJ_EDITOR` is already in your Claude settings | Built (Task 14): the window name; `JJ_EDITOR` was already in Claude's settings. |
| B9 | tmux starts by itself in a new terminal window, in the folder you were last in | Y, G | Adapt | Yours, moved from iTerm2 to kitty. One part goes to the Lab: a new session per window (yours) or attach to the running one (Setup A's) | Built (Task 11). Lab (2026-12-03): `pickup`, rejoin the last detached session, else a new one. |
| B10 | `clear` also wipes the scrollback | G | Yes | | Built (Task 14). |
| B11 | `rm` asks before deleting (`rm -i`) | G | Skip | Setup A notes it silently breaks deletes inside Claude | |
| B12 | starship prompt, showing the git branch, the jj change and mise tools | I | Later | Your robbyrussell theme is fine for the first pass | |
| B13 | atuin (synced shell history) | I | Skip | fzf's `Ctrl-R` covers it | |
| B14 | vi-mode on the command line | G | Skip | It would fight your current habits; revisit after vim | |
| B15 | Your helpers: `activate`, `code`, the uv Python PATH loop | Y | Yes | Ported as is | Built (Task 5). |
| B16 | Your work helpers: `utilbox` and the second remote-box helper, `claude-sso`, `claude-login`, Java 17, the cache folder | Y | Adapt | Ported unchanged, into a work layer kept apart from the shared core (see You-1) | Built (Task 5): in the local `zshrc`. |
| B17 | Startup reminder (today: hints for the remote-work helpers) | Y | Adapt | Becomes the tip of the day (J4) | |
| B18 | Secrets file sourced into every shell | Y | Adapt | Replaced by mise (You-5, A24–A26) | **mise is the secrets layer** (2026-12-02): keys live with the project that uses them, in `mise.local.toml` |
| B19 | A variable for where repos live (Setup A's `DEVHOME`) | G | Adapt | `~/repos`, your layout | Built (Task 14): `$REPOS`. |
| B20 | Setup B's git aliases (`gs`, `gca`, `gpr`, the fzf `gb`) | I | Skip | oh-my-zsh's git plugin already gives you `gst`, `gco`, `gcm`… | |

## C. Terminal: kitty

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| C1 | kitty as the main terminal | G, I | Yes | Installed today, config untouched | Built (Task 9); you move in at Task 13. |
| C2 | kitty.conf holds only what differs from the defaults | G | Yes | Short enough to read in one go | Built (Task 9). |
| C3 | `shift+enter` adds a new line in Claude, through tmux | G, I | Yes | Without it, `shift+enter` submits the prompt | Built (Tasks 9 and 10). |
| C4 | `cmd+t` new tab, `cmd+n` new window, both in the current folder | G, I | Yes | | Built (Task 9). |
| C5 | `cmd+k` clears the screen | G | Yes | | Built (Task 9). |
| C6 | Who owns splits: kitty's own (`cmd+d`) or tmux | I | Lab | My lean: tmux owns splits, and kitty maps `cmd` keys to them (D30) || tmux owns splits (lab, 2026-12-03). |
| C7 | Font: a free Nerd Font from Homebrew, at size 18–20 | G | Adapt | Setup A's font is paid. 20 matches your VS Code. File trees need the icons | Built (Task 9): JetBrains Mono Nerd Font, 18. |
| C8 | High-contrast theme, switching with macOS light/dark | I, Y | Adapt | You run VS Code in Default High Contrast | Built (Task 9): hand-made light and dark palettes, every color at 7:1 or better. |
| C9 | Copy on select; apps may write to the clipboard | G, I | Yes | | Built (Task 9). |
| C10 | macOS niceties: window title in the menu bar, quit with the last window | G | Yes | | Built (Task 9). |
| C11 | kitty remote control, so scripts can open tabs | N | Adapt | Replaces the iTerm2 tab-opening in two of your skills | Approved with the design, 2026-12-02: only if a skill needs a kitty tab; tmux windows come first (design 8.10) |
| C12 | Keep iTerm2 installed during the switch | Y | Yes | Remove it once kitty does everything | Built (Task 9): it stays in the Brewfile. |
| C13 | ssh from kitty: fix the "unknown terminal" problem on remote machines | N | Yes | Matters for your remote box | Built (Task 9): ssh from kitty sends `TERM=xterm-256color`. |
| C14 | Lock.app, alacritty | I | Skip | | |

## D. tmux

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| D1 | Prefix key: `Ctrl-b` (today), `Ctrl-a` (Setup A), `Ctrl-Space` (Setup B) | G, I | Lab | | Lab 2026-12-03: `C-Space` |
| D2 | Split with `prefix \|` and `prefix -`, in the current folder | G, I | Yes | The symbol looks like the split | Built (Task 10). |
| D3 | New windows open in the current folder | G | Yes | Setup B's open in `$HOME` | Built (Task 10). |
| D4 | Move between panes without the prefix: `Alt+arrows` | I | Lab | No vim needed. Don't copy Setup B's `Alt+h` / `Alt+l`: they're reversed | Lab 2026-12-03: `Alt+arrows` |
| D5 | `Ctrl+h/j/k/l` moves across tmux panes and vim splits alike (vim-tmux-navigator) | G | Later | Only matters once you use nvim | |
| D6 | Resize with `Alt+Shift+arrows`; hold to repeat | I | Yes | | Built (Task 10). |
| D7 | Window-switching keys (Setup A: `Space` / `Backspace`; Setup B: `t`, and last-window) | G, I | Lab | Yes | Kept Setup A's `prefix Space` / `prefix Backspace` (lab, 2026-12-03). |
| D8 | Mouse on, with your drag / double-click / triple-click copy to the Mac clipboard | Y | Yes | Yours are better than either coworker's | Built (Task 10). |
| D9 | Windows and panes numbered from 1; renumbered when one closes | G, I | Yes | Matches the number row | Built (Task 10). |
| D10 | `prefix r` reloads the config | G, I | Yes | | Built (Task 10). |
| D11 | `prefix s` picks a session with number keys; `prefix X` kills a session safely | G | Yes | Per Setup A, pressing `x` inside the picker can crash tmux 3.8 | Built (Task 10). |
| D12 | Clipboard and passthrough (OSC 52, images) | G, Y | Yes | | Built (Task 10). |
| D13 | Tell tmux what kitty supports (extended keys, links, curly underlines, no flicker); `escape-time 0` | G, I | Yes | Needed for C3 | Built (Task 10). |
| D14 | Dim inactive panes; bright border on the active one | I | Yes | You always know which pane you're in | Built (Task 10). |
| D15 | Prefix highlight in the status bar | I | Yes | Shows the prefix is armed, which helps while learning | Built (Task 10). |
| D16 | Status bar: session, folder, Claude 🔴 summary, time | G, I | Adapt | Combined from both | Built (Task 10): session, folder and time; the Claude 🔴 summary comes in Task 19. |
| D17 | Survive reboots (resurrect + continuum), restoring `claude --continue` | G, I | Yes | | Built (Task 10). |
| D18 | Stop the tmux server when the last terminal closes; restore it next time | G | Later | Opinionated; try the default first | |
| D19 | Plugins install themselves (tpm) | G, I | Yes | | Built (Task 10). |
| D20 | Claude windows get readable names | G, I | Yes | Otherwise the name is Claude's version number | Built (Task 14): `claude:<folder>`. |
| D21 | 🔴 on any window whose Claude is waiting on you | G | Yes | The tmux version of your iTerm2 `cc-status` hooks | |
| D22 | `detach-on-destroy off`: closing a session moves you to another one | G | Yes | | Built (Task 10). |
| D23 | Machine-local tmux overrides file | G | Yes | | Built (Task 10). |
| D24 | `prefix R`: this pane's scrollback in a pager | I | Later | | |
| D25 | `prefix T`: this pane's Claude transcript | I | Later | | |
| D26 | Mark and swap panes | I | Skip | | |
| D27 | vi keys in copy mode; incremental backward search | I | Later | After the vim basics | |
| D28 | Activity and bell alerts | I | Later | D21 covers the case that matters | |
| D29 | Config at `~/.config/tmux/tmux.conf` (you're on `~/.tmux.conf`) | G, I | Yes | | Built (Task 10). |
| D30 | `cmd` keys in kitty that drive tmux, so frequent actions need no prefix | N | Lab | Could reuse your VS Code split keys || No: the prefix keys stay (lab, 2026-12-03). |
| D31 | A tmux menu of your actions, each shown with its key (`display-menu`) | N | Yes | See J3 | |

## E. Sessions, layouts, worktrees

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| E1 | tmuxinator layout per project: `ai` (claude), `editor`, `shell` windows | G | Adapt | What runs in the editor window is You-2 | **Side by side** (mockup B, 2026-12-02): window 1 `work` = Claude left (~58%) + yazi right; window 2 = shell. You want to learn to change layouts yourself (J10). Built (Task 17). |
| E2 | The first start of a project runs `mise install`, then `mise run setup` | G | Yes | Your main work repo already has a `setup` task | Built (Task 17). |
| E3 | `wt new/open/close/ls/prune/layout`, with fuzzy matching and tab completion | G | Adapt | Worktrees go where Claude puts them, `<repo>/.claude/worktrees/<name>`, so your 37 show up | Built (Task 17): `wt new` adds `phil-` (`git config wt.prefix`). |
| E4 | Per-repo layouts, chosen with `git config wt.layout` | G | Yes | | Built (Task 17). |
| E5 | One prune: `wt prune` merged with your `prune-merged-worktrees` skill | G, Y | Adapt | Keeps your skill's safety checks | Built (Task 17): `wt prune` runs the skill's script. |
| E6 | Claude's built-in `claude -w <name> --tmux` | N | Yes | For quick one-off sessions; `wt` for the full layout | Built (Task 17): in KEYS.md; it's Claude's own. |
| E7 | Works in your jj repos | Y | Adapt | Both are colocated with git, so git worktrees still work (Claude already does this) | Approved with the design, 2026-12-02: branch folders use git, not jj, because jj can't see their edits; the `jj` skill gets a rule for that (design 8.7). Built (Task 17). |
| E8 | Your skills tracked and linked one by one: `jj`, `pr-review`, `review-branches`, `worker-supervisor`, `prune-merged-worktrees` | Y | Yes | Skills installed by tools (`cpi-grading`, `fleet`…) are left alone | Approved with the design, 2026-12-02: four tracked; `worker-supervisor` goes in the local folder, because it holds work details (design 8.10). Built (Task 7). |
| E9 | The local copy of `writing-style` | Y | Skip | It's also installed as a plugin; check that they match, then keep the plugin | Done (Task 20): identical to the plugin's copy, so the local copy moved to the backups; the plugin's stays. |
| E10 | Move `worker-supervisor` and `review-branches` from iTerm2 to kitty and tmux | Y | Adapt | They open iTerm2 tabs today | Approved with the design, 2026-12-02: ported to tmux windows or `wt` sessions (design 8.10). Built (Task 20): `review-branches` opens a tmux window `review:<branch>` per branch, and `worker-supervisor` a window `pair:<slug>`, in your session. |
| E11 | drinky-bird | I | Skip | Your `worker-supervisor` does the same job more carefully | |
| E12 | Long-lived sessions on a remote box (ssh + tmux there) | I | Later | A terminal alternative to VS Code Remote for your remote box | |
| E13 | ssh connection reuse (ControlMaster) | I | Later | Speeds up repeated hops; goes in the untracked ssh layer | |

## F. Editors

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| F1 | What runs in the layout's editor window | G | You | You-2 below | **B**: browse and read in the terminal (yazi, glow); files open in micro or VS Code. Built (Tasks 16 and 17). |
| F2 | Neovim with Setup A's plugins (LSPs, file tree, fuzzy finder, git) | G | Later | Depends on F1 | |
| F3 | Review diffs in nvim (`gd`, `gds`) | G | Later | | |
| F4 | git's diff and merge tool | G | Adapt | Diffs: delta in the terminal (F15). Merges: VS Code's merge editor | Built (Task 15). |
| F5 | `EDITOR`, used by `git commit`, `jj describe` and others | G | Adapt | micro, so commit messages open in the pane with normal shortcuts (was `code --wait` before You-2). You have none set today, so it falls back to vim | Built (Task 16). |
| F6 | VS Code `settings.json` and `keybindings.json` in the repo, linked into place | Y | Yes | Your must-have. Changes you make in VS Code show up in the repo as a diff | Built (Task 7). |
| F7 | VS Code extension list, with `vscode:install` and `capture` | Y | Yes | 44 extensions today | Built (Tasks 7 and 8). |
| F8 | VS Code profiles | Y | Adapt | Track the default profile; the second one is a near copy | Built (Task 7): the default profile. |
| F9 | `cmd+k` alone in VS Code blocks every `cmd+k …` chord | Y | Lab | Choose a different key in the keybinding lab || The `cmd+k` binding is gone (lab, 2026-12-03). |
| F10 | The same key for the same idea in VS Code and the terminal (split right, split down, move) | N | Lab | Learn it once, use it in both || VS Code uses tmux's split keys (lab, 2026-12-03). |
| F11 | Repo-specific nvim config (`.nvim.lua`) | G | Skip | | |
| F12 | yazi config tracked (`config/yazi/`): Enter edits in micro, `O` opens in VS Code, markdown preview through glow | N | Yes | Follows from You-2 | Built (Task 16). |
| F13 | micro config tracked (`config/micro/`) | N | Yes | Follows from You-2 | Built (Task 16). |
| F14 | glow, for reading markdown rendered in the terminal | N | Yes | Follows from You-2 | Built (Tasks 12 and 16). |
| F15 | delta: colored, side-by-side diffs for git and jj | N | Yes | How you review Claude's changes without vim (Setup A uses nvim's diffview for this) | Built (Task 15). |

## G. Git and jj

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| G1 | Tracked gitconfig, with your identity (per-client email) in an untracked include | G, I | Yes | Your identity changes with each client | Built (Task 6): personal email by default; the work email for the work and client GitHub orgs. |
| G2 | Homebrew git instead of Apple's | G | Yes | | Built (Task 15). |
| G3 | Defaults: `fetch.prune`, `push.default=current`, `init.defaultBranch=main` | G, I | Yes | | Built (Task 15). |
| G4 | Global gitignore: yours plus Setup B's (`.DS_Store`, `mise.local.toml`, `.envrc`) | Y, I | Adapt | Not Setup B's `.claude` line: it would hide repos' `.claude/skills` | Approved with the design, 2026-12-02: plus `.claude/worktrees/` (design 8.9). Built (Task 15). |
| G5 | jj config tracked | Y, I | Yes | Yours, with the email moved to the untracked layer | Built (Task 6). |
| G6 | `gh` as git's HTTPS credential helper | G | Skip | You use SSH remotes | |
| G7 | git-lfs | G | Later | Only when a repo needs it | |
| G8 | Commit signing | I | Skip | | |
| G9 | ssh config: a shared base seeded once, hosts kept local | I | Adapt | Your hosts are client-specific | Built (Task 6). |

## H. Claude Code

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| H1 | Global `~/.claude/CLAUDE.md`, from the repo | G | Yes | You have none. It's where "how to teach me" lives | Built (Task 18): `claude/CLAUDE.md`, linked to `~/.claude/CLAUDE.md`; it imports the local one. |
| H2 | `settings.json` generated from a shared file plus a machine file | G | Adapt | Your work plugins and auto-mode context go in the machine file | Built (Task 18): `mise run claude:settings`; doctor checks it. |
| H3 | Setup B's alternative: a wrapper adds `--settings` | I | Skip | Only applies when Claude starts through the wrapper, and VS Code's Claude extension may not | |
| H4 | Skills linked one by one | G, I | Yes | Same as E8 | Built (Task 7). |
| H5 | Hooks: Setup A's tmux 🔴 alongside your iTerm2 `cc-status` | G, Y | Adapt | Keep both while you still use iTerm2; drop `cc-status` after | Built (Task 19): both run; going to the window or typing to Claude clears the 🔴. |
| H6 | Stop Claude from reading or editing `.env*`, `mise.local.toml`, `~/.config/mise/config.local.toml` and `~/.config/local-overrides/`, and from running `mise env` | G | Yes | You handle PHI and credentials; these are where the keys now live | Approved with the design, 2026-12-02: only the files that hold key values, not the whole local folder, so Claude can help edit the rest (design 8.10). Built (Task 18), with `mise env`, bare `mise set` and `gh auth token` denied too; since Task 21 in every folder, not only the one Claude runs in. |
| H7 | Status line (`ccstatusline`) | G | Later | | |
| H8 | Claude keybindings file | G | Later | The defaults are fine; revisit in the lab | |
| H9 | `editorMode: vim` in Claude's prompt box | G, I | Skip | Not yet | |
| H10 | Fullscreen TUI; push notifications | G, I | Lab | Try both, keep what feels better | Fullscreen kept; push notifications dropped (the phone isn't on the work VPN). Lab, 2026-12-03. |
| H11 | No "Co-Authored-By: Claude" in commits | G, I | You | Personal preference | **Drop it** (2026-12-02): no attribution line in commits or PR descriptions, like Setup A and Setup B. Built (Task 18): `attribution` off in the shared settings. |
| H12 | `claude-sudo` | I | Skip | | |
| H13 | rtk and claude-mem plugins | G | Later | | |

## I. Other files

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| I1 | psqlrc, irbrc | G | Skip | Not in your history | |
| I2 | mutt, notmuch, nethack, screen | I | Skip | | |
| I3 | Docker Desktop | G | Skip | You use colima. The `docker` CLI isn't installed; check whether you need it | |
| I4 | copy/paste scripts | I | Skip | macOS has `pbcopy` | |

## J. The learning layer (new)

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| J1 | `KEYS.md`: one cheat sheet for every layer (kitty, tmux, shell, Claude, VS Code), with a short "learning now" list at the top | N | Yes | The one source every help feature reads | Built (Task 12). |
| J2 | `prefix ?` opens it in a tmux popup; `q` closes it | N | Yes | Help without leaving what you're doing | Approved with the design, 2026-12-02: replaces tmux's built-in key list, which moves to the menu (design 8.6). Built (Task 12). |
| J3 | A tmux menu (D31) for the actions you haven't memorized yet | N | Yes | Pick from a list; each item shows its key | |
| J4 | A tip at shell start, drawn from the "learning now" list | N, Y | Yes | Your remote-helper reminder, made general | |
| J5 | `keys` command (and `mise run keys`): fuzzy-search the cheat sheet | N | Yes | "how do I split down?" gets you the key | |
| J6 | `keys:check`: fails when `KEYS.md` and the configs disagree, in either direction | N | Yes | So the help never goes stale | |
| J7 | `LEARNING.md`: a log of what felt awkward and what you've mastered | N | Yes | What makes the help improve over time | Built (Task 12). |
| J8 | A coach skill: answers from `KEYS.md`, logs to `LEARNING.md`, suggests replacements for awkward keys, keeps both files in sync with the configs | N | Yes | | **Only when you ask** (2026-12-02): it reads your pane only when asked, and nothing watches in the background |
| J9 | Drills: the coach, in a side pane, asks you to do something ("split this pane down") and checks tmux to see that you did | N | You | Fun and effective, but optional | **Later** (you chose coaching on request only) |
| J10 | Config lessons: the coach walks you through changing a config yourself (first one: the layout file) and checks the result with you | N | Yes | You said you want to learn to configure layouts | |

## K. How we build it

| # | Feature | From | Rec | Note | Decision |
|---|---|---|---|---|---|
| K1 | Build in phases, each ending in something you use that day. Phase 1 changes no behavior; it only captures what's on this Mac | N | Yes | | Approved with the design, 2026-12-02: seven phases; the cheat sheet and popup come in phase 2 (design 8.15) |
| K2 | While building: you drive in one pane, Claude works in another and reads your pane only when you ask | N | Yes | | |
| K3 | This file is the decision record | N | Yes | | |
| K4 | Every install runs `--dry-run` first and shows you the diff | N | Yes | | |
| K5 | Keybinding lab: try each candidate key for a few minutes during the setup session, then keep it or swap it. Later swaps go through the coach | N | Yes | How the Lab rows get decided. Shortened from "a day per key" because everything should be done in the first sitting | |
| K6 | One kickoff prompt starts the setup: a fresh Claude reads the design, the plan and this file, then walks you through the phases | N | Yes | You said the setup session is the investment that matters (2026-12-02) | |
| K7 | Progress is kept in a file, so a new session can pick up where the last one stopped | N | Yes | The setup is too big for one Claude context | |
| K8 | You switch into kitty and tmux as soon as they work, and build the rest from inside them | N | Yes | The keybinding lab then happens in real use | |
| K9 | A final check that the install works from scratch (a dry run against an empty home folder; a spare Mac account if your IT allows one) | N | Yes | The point is portability; this proves it before the next laptop does | |
| K10 | The session ends with a navigation check: you open a branch session, move between Claude and files, switch to the shell window and back, make a pane fill the screen, jump to another branch's session, and open help, each once and without prompting | N | Yes | Your "basic understanding of how to navigate the tmux branch" | |

## What the first setup session must deliver

Decided 2026-12-02, in your words: "the dotfiles fully set up with all of the
recommendations of the features installed, with the unified Setup B mise
installer alongside the features that we agreed upon from both Setup A and
Setup B's setup, with basic understanding of how to navigate the tmux branch."

- Every **Yes** and **Adapt** row is built and working, installed through the
  mise tasks.
- Every **Lab** row is decided during the session (K5).
- **Later** and **Skip** rows stay out. You can still flip any row when you
  read the design.
- You pass the navigation check (K10).

The design, `docs/superpowers/specs/2026-12-02-dotfiles-design.md`, was
approved on 2026-12-02, including the calls in its section 11. Where this
record and the design disagree, the design wins.

## Your calls

- **You-1. Where work-specific config lives.** **Decided 2026-12-02:** in
  untracked local override files read at runtime, like Setup A's, made easier
  to use (A20–A23). The GitHub repo turned out to be private, but client
  details still stay out of it.
- **You-5. Where API keys live** (B18). **Decided 2026-12-02: B.** mise is
  the layer for all secrets. Each key lives with the project that uses it, in
  that repo's untracked `mise.local.toml`; the rare key needed everywhere goes
  in the local-overrides folder's `mise.toml`.
- **You-2. What runs in the editor window** (F1). **Decided 2026-12-02: B.**
  Browse and read in the terminal (yazi file explorer with a preview pane,
  glow for rendered markdown); files open in micro or VS Code. No vim yet.
  Chosen as the most flexible option.
- **You-3. Claude attribution in commits** (H11). **Decided 2026-12-02:**
  drop it. There's no "Co-Authored-By: Claude" in commits and no "Generated
  with Claude Code" in PR descriptions.
- **You-4. Drills** (J9). **Decided 2026-12-02:** coaching only when you ask
  (option A), after an interactive setup session with Claude, which is the
  investment that matters most. Drills are Later.

## Decided in the keybinding lab

B9 (new session or attach), C6, D1, D4, D7, D30, F9, F10, H10.
