# Build progress

The building Claude updates this file at the end of every task and phase,
and before a session ends. The next session starts here. Never put client
details or key values in it.

## Where things stand

- **Done:** the design (approved 2026-12-02), the build plan, Task 1 (the repo skeleton and
  test harness), Task 2 (`install`, the manifest engine) and Task 3 (the local folder,
  `local:init`, `local`), Task 4 (`doctor` with the leak check) and Task 5 (the shell, split by
  topic), Task 6 (git, jj and ssh; the identity in the local folder) and Task 7 (VS Code, skills
  and the tmux config captured), Task 8 (the Brewfile, `brew:install`, `brew:audit`, `capture`),
  so **Phase 1 is done**. `mise run test` passes: 81 tests, in about 3 minutes (starting a
  program is slow on this Mac, sandbox or not).
- **Live in `~` so far:** `~/.config/mise/` (links to `config.toml` and `tasks/`), and
  `~/.config/local-overrides/` from the templates, linked as `~/.config/mise/config.local.toml`
  and `~/.config/jj/conf.d/local.toml`. `~/.zshrc` and `~/.zprofile` link into the repo; the
  client lines (`utilbox`, the second remote-box helper, `claude-sso`, `claude-login`, Java 17,
  the cache folder, the reminder, `source ~/.secrets.zsh`) are in the local `zshrc`. The old
  files are in `~/.local/state/dotfiles/backups/20261202-145749/`. A new shell has the same
  functions, aliases, exports and PATH as before, plus `DOTFILES` and `LOCAL_OVERRIDES_ZSH`.
- **Task 6, live:** `~/.config/git/config`, `~/.config/git/ignore` and `~/.config/jj/config.toml`
  link into the repo. The identity is in the local `gitconfig` (plus `gitconfig-work`) and
  `jj.toml`. `~/.ssh/config` is the repo's seed (an `Include` of the local `ssh_config`, then
  `github.com`); the work hosts and the second GitHub alias moved, unchanged, to the local
  `ssh_config`. Today's `~/.ssh/config` and `~/.gitconfig` are in
  `~/.local/state/dotfiles/backups/20261202-152412-task6/`; the old git ignore and jj config
  in `…/backups/20261202-152414/`. Both GitHub aliases still authenticate.
- **Task 7, live:** VS Code's `settings.json` and `keybindings.json` link into `vscode/` (same
  values as before, now with a comment on each line). `jj`, `pr-review`, `review-branches` and
  `prune-merged-worktrees` link from `claude/skills/`; `worker-supervisor` lives in the local
  `skills/` and is linked back. The other skills in `~/.claude/skills` are untouched. The old
  files and folders are in `~/.local/state/dotfiles/backups/20261202-153535/`.
  `config/tmux/tmux.conf` is a copy of `~/.tmux.conf`, not linked until Task 10.
  `vscode/extensions.txt` lists the 44 extensions; `mise run vscode:install` installs any missing.
- **Task 8:** `Brewfile` (1 tap, 25 formulae, 4 casks, each with a comment) was dumped from this
  Mac; `mise run brew:audit` prints nothing (they match). `mise run capture` rewrites the
  Brewfile and `vscode/extensions.txt` from what's installed. Nothing in `~` changed.
- **Task 9, live:** `~/.config/kitty/` holds links to `kitty.conf` and the two theme files
  (`light-theme.auto.conf`, `dark-theme.auto.conf`); kitty's own commented-out default
  `kitty.conf` is in `~/.local/state/dotfiles/backups/20261202-161409/`. The font cask
  `font-jetbrains-mono-nerd-font` is installed. In kitty (outside tmux), `ssh` sends
  `TERM=xterm-256color`. The local `mise.toml` has one `[env]` line that makes `brew bundle` skip
  azure-cli (see Waiting on Phil).
- **Task 10, live:** `~/.config/tmux/tmux.conf` links into the repo (the full config: splits,
  Alt+arrows, your mouse copy bindings, kitty features, dimmed inactive panes, the status bar,
  the plugins). tpm, prefix-highlight, resurrect and continuum are cloned into
  `~/.config/tmux/plugins/`. `~/.tmux.conf` moved to
  `~/.local/state/dotfiles/backups/20261202-162758-task10/`. **The running tmux still has
  the old config**: Claude may not restart or reload it, so `mise run local` says tmux.conf is
  "not wired yet … restart tmux to load it" until you do (Waiting on Phil).
- **Task 11, live:** a new kitty window (or iTerm2 window) starts tmux by itself: a fresh
  session in the folder you were last in (`TMUX_AUTOSTART=new`, the top line of
  `zsh/40-terminal.zsh`). Never in VS Code's terminal, inside tmux, in Claude's shells, or in a
  shell with no terminal.
- **Task 12:** `KEYS.md` (the cheat sheet: kitty, tmux, shell, Claude and VS Code keys, and a
  "Learning now" list of 7) and `LEARNING.md` (the learning log) are in the repo. In tmux,
  `prefix ?` shows KEYS.md through glow in a popup; glow is installed. (Your running tmux gets
  `prefix ?` when it loads the new config.)
- **Task 14, live:** plain `claude` resumes this folder's last conversation (`claude --new`
  starts fresh; `cladue` and `laude` work too); in tmux the window shows `claude:<folder>`
  while it runs. fzf (`Ctrl-R`, `Ctrl-T`, `Alt-C`) and zoxide (`z`, `zi`) are installed and
  load in new shells. `clear` also wipes the scrollback; `$REPOS` is `~/repos`.
- **Task 15, live:** node 26.8.2 and bun 1.3.14 now come from mise
  (`~/.local/share/mise/installs/`), the same versions as Homebrew's, which stay installed. git
  is Homebrew's (2.56.1) and diffs page through delta, side by side, in git and jj. git has
  `fetch.prune`, `push.default = current`, `init.defaultBranch = main` and VS Code as its merge
  tool; jj uses VS Code for `jj resolve`. The global ignore list gained `.DS_Store`,
  `mise.local.toml`, `mise.local.keys.json`, `.envrc` and `.claude/worktrees/`. `doctor` has a
  `mise` section.
- **Task 16, live:** yazi 26.9.1 (the file browser) and micro 2.0.15 (the editor) are installed
  and their configs linked into `~/.config/yazi/` and `~/.config/micro/`. In yazi, Enter on a
  text file opens micro in the same pane, `O` opens VS Code, and `.md` files preview rendered by
  glow (through the piper plugin, installed in `~/.config/yazi/plugins/`). `$EDITOR` and
  `$VISUAL` are micro, so `git commit` and `jj describe` open micro in new shells. KEYS.md has
  yazi and micro sections.
- **Task 17, live (phase 3 ends):** `wt` is in every new shell, and tmuxinator is installed with
  `~/.config/tmuxinator` linked to the repo's folder. `wt new <branch>` makes the branch
  (as `phil-<branch>`: `wt.prefix` in the shared git config) off origin's default branch, its
  folder in `<repo>/.claude/worktrees/`, and a session `<repo>-<folder>` running the default
  layout: window `work` with Claude left (58%) and yazi right, window `shell`. `wt open`, `ls`,
  `close`, `prune` (through the prune-merged-worktrees script) and `layout` work, with fzf
  matching and Tab completion. The `jj` skill now starts with the branch-folder rule: in a
  branch folder, use git. A smoke test ran `wt new`, `ls` and `close` for real on a scratch repo
  in a private tmux server, not yours; you haven't run it yet.
- **Task 18, live:** `~/.claude/settings.json` is generated now: `mise run claude:settings`
  merges `claude/settings.json` (model, theme, voice, `JJ_EDITOR`, the superpowers plugins,
  attribution off, and a deny list that keeps Claude's tools away from the files holding keys)
  with the local `claude-settings.json` (the work plugins and marketplaces, auto mode's work
  context, the iTerm2 status hooks). The old file is in the backups. `~/.claude/CLAUDE.md` is
  linked from `claude/CLAUDE.md` and imports the local one. `claude:install` installs Claude Code
  only where it's missing. doctor has a `claude` section.
- **Task 19, live (the Claude half):** Claude's hooks put a 🔴 on the tmux window of a Claude
  that's waiting (it asked for permission, or finished its turn while you were elsewhere) and
  take it off when you type to it. The scripts are linked into `~/.config/claude/hooks/` and
  `~/.config/tmux/`; `~/.claude/settings.json` was regenerated (old one in the backups), and the
  iTerm2 `cc-status` hooks still run beside them. **The tmux half** (the 🔴 summary in the status
  bar, and going to a window clears its flag) is in `tmux.conf`, which your running tmux hasn't
  loaded: it starts working when you move into the repo's tmux (Task 13).
- **Task 20, live:** the two skills that opened iTerm2 tabs now use tmux. `review-branches` opens
  one window `review:<branch>` per branch in the session you ask from, in the background, and
  types the Claude command into its shell; outside tmux it prints the command instead.
  `worker-supervisor` (in the local folder) opens its pair as a window `pair:<slug>` in your
  session, or its own session when run outside tmux. The local `writing-style` was identical to
  the plugin's, so it's in the backups now and the plugin's is the one Claude uses.
- **Phase 4 is committed** ("Phase 4: Claude Code from the repo"). The generated settings still
  carry this Mac's 51 work plugins, its marketplaces and auto mode's work context.
- **Task 21, live:** `mise run secret:add NAME` (in a repo, or `--global`), `secret:ls` and
  `secret:rm` work from any folder. Claude ran the canary check with a fake value in a scratch
  repo: unset outside it, set inside, `[redacted]` from a mise task, and Claude's Read tool
  refused the keys file, then removed it. That check found the deny rules only covered files below
  the folder Claude runs in, so `~/.claude/settings.json` now also denies the key files in every
  folder (`//**/`). No real key has moved yet: that's Task 22, and yours to type.
- **`mise run doctor` passes** on this Mac: links, local, leaks, brew, vscode, mise and claude are
  `OK`; the only warning is tmux "not wired yet".

## Waiting on Phil

- ~~A keychain dialog may be waiting on your screen.~~ **Done 2026-12-03.** The https
  `git ls-remote` in two work repos hung because Homebrew's `git-credential-osxkeychain` (the
  `git` since Task 15) needed macOS's leave to read your saved GitHub login. You clicked
  **Always Allow**, and both work repos now reach their remote.
- **ssh to GitHub is blocked on this network; HTTPS works.** A third work repo's ssh remote, and
  this repo's own ssh `origin`, both time out before ssh even starts, on port 22 and on GitHub's
  port 443 (`ssh.github.com`) alike. HTTPS gets through. This repo was pushed (2026-12-03)
  through a second remote, `origin-https`, with git using gh's login for that one push, because
  the login in the keychain is an account that can't see this private repo. On another network
  the ssh remotes may work as they are.

Phil is away until Task 23; the building Claude works around these and moves on.

- **Task 22, the five keys (all yours; phase 5 ends with it).** Claude never sees a value, so
  this one waits for you. `~/.secrets.zsh` is untouched and still loaded by every shell until
  step 3, so nothing breaks in the meantime.
  1. List the names (names only): `grep -o '^export [A-Za-z_]*' ~/.secrets.zsh`
  2. For each name, pick its home, then paste the value at the prompt (it isn't shown):
     - used by one project: `cd` into that repo, then `mise run secret:add NAME`
     - that, and also by VS Code runs started outside its terminal: the same, plus whatever that
       repo already uses for VS Code (its env file, say)
     - used outside any project: `mise run secret:add --global NAME`
     - add `--dry-run` first to see which files it writes; `mise run secret:ls` (or
       `secret:ls --global`) then lists the names stored.
     - If `--global` says the local `mise.toml` "already loads another file with _.file", it
       stored nothing: merge the line it prints into that entry, then run it again.
     - The previous client's package-index login: my recommendation is to delete it if that
       work is over (a login for a finished engagement is only a risk); if you still need it,
       store it with `secret:add` in the repo that installs from that index.
  3. Retire the file: take the `source ~/.secrets.zsh` line out of
     `~/.config/local-overrides/zshrc`, then delete `~/.secrets.zsh`. Then tell Claude, which
     takes the file's two deny rules out of `claude/settings.json`; you run
     `mise run claude:settings`.
  4. Check: in a new shell outside any project,
     `for n in NAME1 NAME2 NAME3 NAME4 NAME5; do [ -n "${(P)n-}" ] && echo "$n set"; done` prints
     nothing; inside each project its keys are set (`mise run secret:ls` names them); the work
     check passes; anything in VS Code that used a key still works.
  5. Claude then does the phase-end routine and the commit "Phase 5: keys live with their
     projects".

- **Task 4, Step 5:** write your private words into `~/.config/local-overrides/private-words`,
  one per line (for example, the colleague named in the `utilbox` error message). Claude never
  reads that file; `doctor` checks the repo for them without printing them. Then run
  `mise run doctor`.
- **Task 7, Step 5 (quick check):** change one VS Code setting, see it in
  `jj diff --git vscode/settings.json`, then change it back. (The link is verified; this is the
  hands-on check.) Also start a new Claude session and check it lists the five skills.
- **Phase 1 end (Task 8, Step 5):**
  - Try what Phase 1 added: open a new terminal (your helpers are there), and run
    `mise run doctor`, `mise run local`, `mise run brew:audit` and `mise run capture --dry-run`.
  - Run the parts of the Phase 1 work check that need you (the table at the bottom):
    `utilbox`, the second remote-box helper, `claude-login`, and VS Code Remote. Claude checked
    the rest.
- **Task 10, Step 2 (when you're ready, at the latest in Task 13):** restart tmux so it loads
  the new config: close your sessions' work, then `tmux kill-server` and start tmux again (or,
  to keep the sessions, `tmux source-file ~/.config/tmux/tmux.conf` in each server once). Then
  `mise run local` shows `tmux.conf OK`. Things to notice: inactive panes are dimmed, the active
  border is yellow (dark gold in light mode), the status bar shows `^B` in yellow while the
  prefix is pressed, and the prefix is still Ctrl-b.
- **Task 13 (all yours; phase 2 ends with it):**
  1. Quit this Claude session; open kitty (tmux starts); in the repo run `claude --continue`.
     Restart tmux first (Task 10, Step 2) so it has the new config.
  2. The lab, one row at a time, with Claude: D1 the prefix (`C-b`, `C-a` or `C-Space`); D4
     `Alt+arrows` between panes; D7 switching windows (`prefix Space`/`prefix BSpace`, or
     `prefix t`); C6/D30 kitty `cmd` keys that drive tmux splits; B9 `new` or `attach`; F9
     another VS Code key for split left; F10 the same split keys in VS Code and the terminal;
     the menu key for Task 24. Each result goes in the decision record, `KEYS.md` and
     `LEARNING.md`.
  3. Then `jj commit -m "Phase 2: kitty, tmux and the lab keys"`, after the work check for
     phase 2 and `mise run doctor`.
  - Check first in the lab: kitty's `macos_option_as_alt` is `no` (its default), so if `Alt+←`
    doesn't move between panes in kitty, add `macos_option_as_alt left` to kitty.conf. The
    same setting decides whether fzf's `Alt+c` works: with it at `no`, Option+c types `ç`.
  - Also for the lab: tmux's `Alt+arrows` and `Alt+Shift+arrows` keep those keys from micro,
    where on a Mac they move by word, move a line and select by word. If you keep them for
    panes, micro's word keys could go on `Alt+b`/`Alt+f` (they need Option as Alt too).
- **Task 15, Step 3:** in a repo with changes, run `git diff` and `jj diff`: both page through
  delta, old on the left and new on the right (`n`/`N` jump between files, `q` quits). If side
  by side is too cramped in a narrow pane, set `side-by-side = false` under `[delta]` in
  `config/git/config`.
- **Task 20, the H10 lab** (yours: keep or drop each, then tell Claude to record it in Lab results
  and, for a keep, add it to `claude/settings.json`):
  - *Fullscreen mode:* the conversation draws on its own screen, like micro or yazi: the prompt
    box stays at the bottom, no flicker, mouse support, flat memory in long sessions. tmux's search
    and Cmd+F no longer see the conversation (Ctrl+o, then `/`, searches it). Try it for one
    session with `CLAUDE_CODE_NO_FLICKER=1 claude`. (`/tui fullscreen` keeps it, but writes the
    live settings file, so `claude:settings` will then name `.tui`.)
  - *Push notifications:* to your phone, through the Claude app, when Claude needs you. They need
    Remote Control (`/remote-control`) and the app signed in to the same claude.ai account; they
    don't work with an API key. Turn on "Push when actions required" in `/config`. They're
    settings, not per session, so `claude:settings` will name the key you turn on.
  - From the Claude Code docs (code.claude.com: fullscreen, remote-control, mobile pages).
- **Task 20, Step 2, after you're in the repo's tmux:** ask a Claude to review a real branch
  ("review the branch X"). A window `review:X` appears in your session with a Claude in the
  branch folder; approve the `tmux` and `git worktree` commands it runs outside the sandbox.
  The pair launcher (`worker-supervisor`) works the same way, as window `pair:<slug>`.
- **Task 19, Step 4, after you're in the repo's tmux (Task 13):** start a Claude in window 2 and
  give it something that needs permission, then go to window 1. A 🔴 appears in front of window
  2's name and, with the session's name, in the status bar before the time. Going to window 2
  clears it. Also: a Claude that finishes its turn while you're in another window gets a 🔴 after
  3 seconds. A Claude session started before the settings changed (19:08 today) may not run
  the hooks until you restart it.
- **Task 18, Step 4:** in a new Claude session, `/memory` lists `~/.claude/CLAUDE.md` and the
  local CLAUDE.md it imports. A new commit made by Claude has no `Co-Authored-By` line.
  - Inside a Claude session, doctor's `local` section now says `mise.toml` is MISSING: the new
    deny rules stop Claude's sandbox from even seeing that file. In your own shell it's `OK`.
  - Changing a setting with `/config`, `/model` or `/plugin` now writes the live file, and the next
    `mise run claude:settings` (and doctor) names the key: copy the change into
    `claude/settings.json`, or the local file for a work plugin, then run it again.
- **Task 17, Step 4:** on a real repo, `wt new <test branch>`: the session opens with Claude on
  the left, yazi on the right and a shell in window 2. Edit a file in the branch folder and ask
  that Claude "what changed here?": it should answer with git, not jj. `prefix d`, then
  `wt open` jumps back. In the shell window, read a diff through delta; edit a file from yazi.
  `wt close` when you're done (it asks if files changed).
- **Task 17, Step 5 (the first config lesson, J10):** with Claude coaching, change
  `main-pane-width 58%` to `50%` in `config/tmux/tmux.conf`, or add a pane under `panes:` in
  `config/tmuxinator/default.yml`. Start a new session, see the change, keep it or revert it,
  and add a line to `LEARNING.md`.
- **Phase 3 end:** try what phase 3 added (the shell upgrades, delta, yazi and micro, `wt`), and
  the work-check parts that need you (the table below).
- **Task 16, Step 3:** in a repo, run `yazi`. Enter on a file opens micro, and `ctrl+q` comes
  back to yazi; `O` opens the file in VS Code; a `.md` file previews rendered, in light and in
  dark mode. In a scratch repo, `git commit --allow-empty` opens micro (save with `ctrl+s`,
  then `ctrl+q`).
  - The micro colorscheme was yours to pick; I set `simple`, which uses only kitty's 16 colors
    and so follows its 7:1 light and dark themes. Two spots to look at in light mode: search
    matches are black on dark gold, and errors are on a red background. To try others:
    `ctrl+e`, then `set colorscheme ` and Tab. That rewrites `config/micro/settings.json`
    without its comments; tell Claude the name instead and it will set it.
- **Task 14, Step 3:** in a folder with history, plain `claude` resumes it; `Ctrl-R` searches
  your history; `cd ~/repos/dotfiles` once, then `z conf` from anywhere jumps there.
  (`Alt-C` in kitty needs Option to act as Alt: see the Task 13 note.)
- **Task 12, Step 3:** after tmux runs the new config, press `prefix ?`: the cheat sheet
  appears, and `q` closes it.
- **Task 11, Step 3:** open a new kitty window: tmux starts. Open VS Code's terminal: it
  doesn't. (Until you restart tmux, a kitty window joins your running server, old config and
  all.)
- **Task 9, Step 3:** open kitty and check the text size (18) and the font; switch macOS to dark
  mode and back, and the theme follows. Too small or too big? Change `font_size` in
  `config/kitty/kitty.conf` (cmd+plus tries a size for one window).
- **Task 9, Step 4:** from kitty (not inside tmux), `ssh` to the remote box, then run
  `echo $TERM; tput cols` there. It should say `xterm-256color` and a number. If you'd rather
  have `kitten ssh` (it copies kitty's own terminal type over, so kitty-only features work on the
  box too), say so and it replaces the `ssh` function in `zsh/40-terminal.zsh`.
- **Task 9, azure-cli:** Homebrew moved azure-cli from a formula to a cask, and `brew bundle`
  can't look up the old formula, which this Mac still has (2.89.0). For now the local `mise.toml`
  skips it (`HOMEBREW_BUNDLE_BREW_SKIP`). To swap: `brew uninstall azure-cli && brew install
  --cask azure-cli` (the old formula can't be reinstalled afterwards; your `~/.azure` login
  stays), then `mise run capture`, then delete the skip lines from the local `mise.toml`.
- **Task 8, a loose work script:** `~/.local/bin` holds a work proxy helper (a zsh script) that
  isn't in the repo or the local folder. It works where it is. If you want it tracked, move it
  into the local folder; it names a work host, so it can't go in the repo.

- **Next:** Task 23, with you. Tasks 13 and 22 are yours (above); the Phase 2 commit waits for
  the lab, and the Phase 5 commit for the keys.
- **Session:** Phil runs Claude in VS Code's terminal or iTerm2 until Task 13,
  then in kitty, inside tmux.

## Tasks

| Task | What | Status | Commit |
|---|---|---|---|
| 1 | Repo skeleton and test harness | done | `lnsukpuv` |
| 2 | `install`, the manifest engine | done | `soopyolk` |
| 3 | The local folder, `local:init`, `local` | done | `nyynyoxv` |
| 4 | `doctor` with the leak check | done (private words open) | `pwxrwyoo` |
| 5 | Shell moves in, split by topic | done | `rltwowym` |
| 6 | git, jj, ssh; identity to the local folder | done | `xozonrvp` |
| 7 | VS Code, skills and the tmux config captured | done | `zsknzrvp` |
| 8 | Brewfile, brew tasks, `capture` (phase 1 ends) | done | `tpwqksml` |
| 9 | kitty | done (Phil's checks open) | `okmsywov` |
| 10 | tmux at its new path, with plugins | done (your restart open) | `uvtxozkl` |
| 11 | tmux starts by itself in kitty | done (your check open) | `lywvskqn` |
| 12 | `KEYS.md`, `LEARNING.md`, the help popup | done (your check open) | `qoqtyyrm` |
| 13 | Move into kitty and tmux; the lab (phase 2 ends) | waiting on Phil | |
| 14 | `claude` resume, fzf, zoxide | done (your check open) | `ztztpstk` |
| 15 | Runtimes under mise, git defaults, delta | done (your check open) | `uomrtomz` |
| 16 | yazi, micro, glow | done (your check open) | `mllvzvqq` |
| 17 | The layout and `wt`; jj rule (phase 3 ends) | done (your checks and the lesson open) | the Phase 3 commit |
| 18 | Claude install, CLAUDE.md, generated settings | done (your check open) | `lulxxmto` |
| 19 | tmux 🔴 flags | done (your check open) | `ptrzpmpn` |
| 20 | Skills off iTerm2; H10 lab (phase 4 ends) | done (your Step 2 and the H10 lab open) | `lyypzmtk` |
| 21 | `secret:add`, `secret:ls`, `secret:rm` | done | `xlyxkkwk`, `uxzmynzl` |
| 22 | The five keys move (phase 5 ends) | skipped: no work under way, so no keys to move (Phil, 2026-12-03). `~/.secrets.zsh` stays as it is | |
| 23 | `keys` and `keys:check` | done (no tests, per Phil; `keys:check` passes on the real configs, and caught a broken copy) | the Task 23 commit |
| 24 | Tip, menu, coach (phase 6 ends) | done (no tests, per Phil) | the Task 24 commit |
| 25 | `setup` and the removals | done (no tests, per Phil): `mise run setup` runs the nine steps; nvm, direnv and Homebrew's node and bun uninstalled; Homebrew's bash kept (scripts may use bash 5); `wd` and the iTerm2 hooks kept for now | the Task 25 commit |
| 26 | From scratch and navigation checks (build ends) | from-scratch check passed 2026-12-03 (`setup --dry-run` in an empty home: 9 steps, 44 links and seeds, exit 0; it caught `brew_missing` reading Homebrew's download line as a program, now fixed); the navigation check is Phil's | |

## Questions coming up

Ask each one when its task arrives, one at a time, with a recommendation.

- **Task 6:** which email should git use, and which should jj use? jj's
  config sets its own email, apart from git's, and this repo's first two
  commits carry jj's. Fix the author of those commits before any push, if
  needed.
- **Task 7:** does `python.defaultInterpreterPath` point at one machine or
  repo? If so, does it move into that repo's `.vscode/settings.json`?
- **Task 9:** which Nerd Font, and which size, 18 or 20?
- **Task 9:** for ssh from kitty, `kitten ssh` or `TERM=xterm-256color`?
- **Task 16:** which micro colorscheme? (Set to `simple` for now; see Waiting on Phil.)
- **Task 17:** should `wt new` add the `phil-` prefix to branch names? (Yes for now, through
  `git config wt.prefix`; see Decisions.)
- **Task 20:** remove the local `writing-style` copy, if it matches the
  plugin? (It matched: moved to the backups, per your "take your recommendation"; see Decisions.)
- **Task 22:** which of the three homes for each key? And keep or delete the
  previous client's package-index login? (Yours, in Task 22 above, with my recommendation.)
- **Task 25:** remove `cc-status`, if iTerm2 is retired? Remove Homebrew's
  node and bun?

## Lab results

| Row | Question | Candidates | Decision | Date |
|---|---|---|---|---|
| D1 | tmux prefix | `C-b` (today), `C-a` (Setup A), `C-Space` (Setup B) | `C-Space`: easier on the hands, clashes with nothing (macOS's input-source shortcut is off) | 2026-12-03 |
| D4 | moving between panes | `Alt+arrows`, no prefix | `Alt+arrows`: one key press; micro loses `Alt+↑`/`Alt+↓` (move a line) inside tmux, and `ctrl+←`/`ctrl+→` still move by word | 2026-12-03 |
| D7 | switching windows | `prefix Space` and `prefix BSpace` (Setup A), or `prefix t` (Setup B) | `prefix Space` / `prefix Backspace`: felt natural; `prefix 1`, `2`… still jump straight to a window, and `prefix t` stays the clock | 2026-12-03 |
| C6, D30 | who owns splits, and the kitty `cmd` keys | tmux owns splits; kitty `cmd` keys send tmux keys | tmux owns splits, with `prefix \|` and `prefix -`; no kitty `cmd` split keys | 2026-12-03 |
| B9 | tmux at kitty start | `new` session per window, or `attach` to one | `new`: a fresh session in every kitty window or tab. Tried `pickup` first (rejoin the last detached session), but a new tab showing an old session was confusing. Leftover sessions end with `prefix X` | 2026-12-03 |
| F9 | VS Code's `cmd+k` split-left conflict | another key for split left | the `cmd+l`/`cmd+k`/`cmd+o` split keys are gone (unused), so `cmd+k …` works again | 2026-12-03 |
| F10 | shared split keys | the same keys in VS Code and the terminal | VS Code takes tmux's: `Ctrl+Space` then `\|` or `-`; `Ctrl+Space Ctrl+Space` opens suggestions | 2026-12-03 |
| — | the key that opens the menu | lab picks | no key: Task 24's items (Cheat sheet, Reload config, Switch session…, each with its key) go into tmux's right-click menu, which Phil loves | 2026-12-03 |
| H10 | Claude's fullscreen mode and push notifications | keep or drop each | fullscreen: kept (`"tui": "fullscreen"` in `claude/settings.json`); push notifications: dropped, since the phone can't reach the work network without its VPN | 2026-12-03 |

## Decisions made during the build

Record each decision that isn't in the plan or the design: the date, the
decision, and why. A decision that changes a row also goes in the decision
record's Decision column.

- **2026-12-02:** Claude hands every sandbox-blocked command to Phil as a commented script,
  `.superpowers/run/NN.sh`, that saves its output to `NN.log` beside it, so Claude reads the
  result itself. Phil asked for this instead of `!` commands. The long scratchpad path wrapped
  and broke on paste, so the scripts live in the repo's ignored `.superpowers/` folder.
- **2026-12-02:** The repo has a tracked `.gitignore` (`.superpowers/`, `mise.local.toml`,
  `mise.local.keys.json`). The plan didn't list one; without it, a fresh clone would commit the
  build scratch.

- **2026-12-02 (after Task 3):** Phil changed the hand-off for the rest of the build: Claude
  shows each dry run in its reply, then runs `.superpowers/run/NN.sh` itself with the sandbox
  off, still saving `NN.log`. A supervisor session approves the permission prompts. Questions
  that are Phil's to answer, the work check, and anything he tries by hand still go to him.
- **2026-12-02 (Task 3):** `mise run local` found a real `~/.gitconfig` (a stray, since git reads
  it after `~/.config/git/config`). Task 6 moves the identity into the local folder and deals
  with it.

- **2026-12-02 (Task 5):** a run-script bug: with the sandbox off, `$TMPDIR` is a different
  folder, so copying the prepared local zshrc failed and the script went on to
  `install --force`. For about a minute `~/.zshrc` was linked while the local zshrc was still
  the template. Fixed by rerunning with the full path; run scripts now stop on any failed step.
  A shell opened in that minute is missing the work helpers: close it and open a new one.

- **2026-12-02 (Task 6, Phil's answer):** git and jj use your Gmail by default. Repos whose
  GitHub remote is in one of the four work and client orgs keep the work email: git picks it by
  remote (`includeIf "hasconfig:remote.*.url:…"` in the local `gitconfig`, both URL forms), jj by
  folder (`[[--scope]]` in the local `jj.toml`, which lists the one work
  repo that uses jj). A new work repo that uses jj needs a line there. The org names live only in
  the local folder.
- **2026-12-02 (Task 6):** this repo's eight local commits were re-authored to your Gmail
  (`jj metaedit --update-author`). `Initial commit` is already on GitHub (`main@origin`) and
  keeps the work email; changing it would mean moving `main`.
- **2026-12-02 (Task 6):** the name moved to the local folder along with the email, so neither
  the repo's git config nor its jj config holds any identity. The plan kept the name in the
  repo's jj config; a test now checks that neither file names anyone.
- **2026-12-02 (Task 6):** `~/.gitconfig.pre-migration.bak` (an older copy of `~/.gitconfig`)
  is still in `~`. Git doesn't read it; it's left for you to delete or keep.

- **2026-12-02 (Task 7):** `python.defaultInterpreterPath` is `/opt/homebrew/bin/python3`, the
  same on any Mac with this setup, so it stays (no question needed).
- **2026-12-02 (Task 7):** VS Code's two files got a `//` comment on each line (JSONC); checked
  to parse to exactly the old values, keys in the same order.

- **2026-12-02 (Task 8):** the Brewfile holds taps, formulae and casks only
  (`brew bundle dump --taps --formulae --casks`). Without those flags Homebrew 7 also writes
  every VS Code extension, which `vscode/extensions.txt` already lists. Homebrew 7 has dropped
  `--describe`: the description comments are always written now.
- **2026-12-02 (Task 8):** `brew:audit` doesn't count an outdated program as missing
  (`brew bundle check --no-upgrade`): today 20 of the 30 entries are outdated, and that is
  `brew upgrade`'s business, not drift. `brew:install` (`brew bundle`) still upgrades them.
- **2026-12-02 (Task 8):** `capture` keeps a 3-line header on the Brewfile and adds a comment
  above each `tap` line, because brew writes no description for taps. It takes `--dry-run`.
- **2026-12-02 (Task 8):** `npm ls -g` has only npm itself and `uv tool list` is empty, so there
  were no global tools to record; `config/mise/config.toml` says so and shows the line format
  Task 15 will use.
- **2026-12-02 (Task 9, decided for Phil):** the font is JetBrains Mono Nerd Font at 18pt.
  JetBrains Mono keeps `0`/`O` and `1`/`l`/`I` clearly apart and has a tall x-height; 18 (not
  20) leaves about 65 columns per pane when Claude and the editor sit side by side on a laptop
  screen. Change `font_size` if it's too small.
- **2026-12-02 (Task 9):** the themes are hand-written, not from kitty's theme list (that needs
  the network): black on white and white on black, every color at least 7:1 against its
  background (WCAG AAA), yellow selection in dark mode and dark blue in light.
- **2026-12-02 (Task 9, decided for Phil):** ssh from kitty sends `TERM=xterm-256color`, which
  every machine knows, rather than `kitten ssh`. It needs nothing on the remote side; you can
  switch after trying it (Waiting on Phil).
- **2026-12-02 (Task 9):** during the build, installs run with `HOMEBREW_BUNDLE_NO_UPGRADE=1`,
  so adding one program doesn't also upgrade the 20 outdated ones (jj and mise among them)
  mid-build. `brew upgrade` is yours to run when you like.
- **2026-12-02 (Task 9):** kitty 0.51 has no `kitty --debug-config` (it's now a menu action in a
  running kitty, `opt+cmd+,`). The config was checked with kitty's own parser instead
  (`kitty +runpy`), which read every setting and key.
- **2026-12-02 (Task 10):** the plugins were installed by a private tmux server with its own
  socket name, which loaded the new config, cloned tpm and the plugins, passed the Step 3 checks
  and was then stopped. Your running server was never touched. `tests/tmux.bats` does the same
  checks on a throwaway server; it runs only outside Claude's sandbox (the sandbox can't make
  tmux's socket), so in the sandbox it says "skip".
- **2026-12-02 (Task 10):** `mise run local` now says WARN "not wired yet … restart tmux" (not
  OFF) when the running tmux started before `~/.config/tmux/tmux.conf` was linked, so `doctor`
  keeps passing until you restart it.
- **2026-12-02 (Task 10):** tmux.conf also runs tpm's `install_plugins` at start (before the
  last two lines), so a new Mac gets its plugins on the first start, as the README says; tpm on
  its own waits for prefix I.
- **2026-12-02 (Task 10):** colors that work in both kitty themes: the dim gray and yellow of
  the theme's own palette for text and borders (7:1 in both), a fixed black on bright yellow for
  the copy selection, tmux's messages and the prefix sign, and a reversed status bar. Your
  `set-titles` lines from `~/.tmux.conf` are kept; Setup A's hook that kills the server when the
  last window closes is not.
- **2026-12-02 (Task 11):** the tests that need a terminal (`need_pty`) now give `script` its
  stdin from `/dev/null`. Before, they skipped whenever stdin wasn't a terminal, which is how
  Claude runs commands even outside the sandbox; now they run there, and still skip inside the
  sandbox. The two iTerm2 autostart tests moved from `tests/zsh.bats` to `tests/terminal.bats`,
  since a shell without a terminal no longer starts tmux.
- **2026-12-02 (Task 14):** fzf's key bindings load only in a shell on a terminal. In a
  script's `zsh -ic` (like `mise run local`'s check) fzf's script prints "can't change option:
  zle". zoxide loads everywhere.
- **2026-12-02 (Task 14):** after Claude exits, the window's automatic naming is turned back
  on, so it stops saying `claude:<folder>` once you're back at the prompt.
- **2026-12-02 (Task 15):** with node and bun in the global `[tools]`, `mise run <task>`
  installs any missing global tool before it runs the task. On a new Mac that means the first
  `mise run` downloads node and bun.
- **2026-12-02 (Task 15):** the read-only brew calls (`brew:audit`, `brew:install --dry-run` and
  capture's dump) set `HOMEBREW_NO_AUTO_UPDATE=1`, so a check never runs `brew update` first.
  That made checks slow, and in the sandbox brew couldn't take its download lock, so doctor
  showed brew OFF. A real `brew:install` still updates first.
- **2026-12-02 (Task 21):** `secret:add` and `secret:rm` have a `--dry-run` too (the plan gave them
  none): it names the keys file and the config line before you type anything. A config whose
  `_.file` already loads some other file is left alone, and nothing is stored; the task prints the
  line to merge in by hand. A config with no `[env]` table gets one at the end.
- **2026-12-02 (Task 21):** the canary check, which the plan gave you, was run by Claude with a
  fake value, since only real values are yours to type. Its step 5 (Claude can't read the keys
  file) failed at first: a rule like `Read(**/mise.local.keys.json)` only covers the folder Claude
  runs in, and the scratch repo was elsewhere. Rules starting with `//**/` (any folder) were added
  for `.env*`, `mise.local.toml` and `mise.local.keys.json`; then the read was refused. The
  `~/`-rules already covered the local folder's files.
- **2026-12-02 (Task 20):** the review and pair windows open in the background (`new-window -d`),
  so you stay where you are; the 🔴 tells you when one needs you. The Claude command is typed into
  the window's own shell, as iTerm2's `write text` did, so it has your full setup and leaves a
  shell in the branch folder when Claude exits. `review-branches` now also prints the launch
  commands when it couldn't open a window (it said "below" but printed nothing).
- **2026-12-02 (Task 20):** the local `writing-style` matched the plugin's copy file for file,
  so it moved to the backups (`~/.local/state/dotfiles/backups/…-task20/`), not deleted;
  moving it back restores it. The local `worker-supervisor` files were backed up before the edit.
- **2026-12-02 (Task 19):** Setup A's five 🔴 scripts are ported as they were, with two guards: each
  always exits 0, so Claude never shows a hook error, and the clear hook does nothing if the tmux
  script isn't installed (it runs before every tool). The Notification hook fires on
  `permission_prompt` and `agent_needs_input`, Setup A's choice; both names checked against the
  installed Claude Code. A finished turn is covered by the Stop hook after 3 seconds, so
  `idle_prompt` (a minute of waiting) isn't needed.
- **2026-12-02 (Task 19):** the status bar shows the summary just before the time, as
  `folder  🔴app,docs  19:07`, and redraws every 5 seconds (it was every 15). With nothing flagged
  it reads `folder  19:07`, as before.
- **2026-12-02 (Task 19):** `mise run test` now also shellchecks the scripts in
  `config/claude/hooks/` and `config/tmux/`.
- **2026-12-02 (Task 18):** the split of the old `~/.claude/settings.json`. Shared: model, effort,
  theme, voice (both keys it had), auto memory, `env` (`JJ_EDITOR`, `MCP_TIMEOUT`), the two
  superpowers plugins and their public marketplace, attribution off, the deny list. Local: the
  other 51 plugins, the two private marketplaces, `autoMode`, and all ten hooks (iTerm2's
  `cc-status`). The dry run changed only `attribution` and `permissions.deny`, so nothing was lost.
  The per-model effort `/effort` had saved (`modelSettings`) was dropped: it's session state, as
  in Setup A's version, and `effortLevel` is still `xhigh`.
- **2026-12-02 (Task 18):** `claude:settings` keeps two refinements from Setup A's: a change in the
  live file only stops it if the new merge would undo it, and the per-model effort doesn't count.
  It names keys and never prints their values. Both settings files may have `//` comment lines,
  which it leaves out, so every line can carry a comment.
- **2026-12-02 (Task 18):** the deny rules, checked against Claude Code's permission docs: `Read`
  and `Edit` of each key file (`**/` means any folder below where Claude works, so `.envrc`
  matches `.env*` too), `Bash(mise env *)` (with or without arguments), `Bash(mise set)` (only
  bare), `Bash(gh auth token *)`. They stop Claude's own tools, not every shell command.
- **2026-12-02 (Task 17):** `wt new` adds the `phil-` prefix, the question that was yours, from
  `wt.prefix = phil-` in the shared git config. A repo whose branch names follow other rules
  turns it off with `git config wt.prefix ""`. The folder and the session use the full branch
  name: `wt new tidy` makes `phil-tidy` in `.claude/worktrees/phil-tidy`, session
  `<repo>-phil-tidy`.
- **2026-12-02 (Task 17):** the `<repo>` in a session's name is the main checkout's folder name
  (Setup A's took it from origin's URL).
- **2026-12-02 (Task 17):** `wt` keeps Setup A's matching, fzf picking, completion and safety
  checks, and drops his `-l`/`-b` options and his Tab-bell wrapper. Its questions want `y` then
  Enter (zsh's one-key `read -q` only reads a terminal, so it can't be tested).
- **2026-12-02 (Task 17):** new branches don't track `origin/main` (`--no-track`); `git push`
  (push.default = current) pushes them under their own name.
- **2026-12-02 (Task 17):** a branch that already has a folder: `wt new` opens it instead of
  failing.
- **2026-12-02 (Phase 4 end, an incident):** the check before the Phase 4 commit found your
  employer's name in `docs/brainstorm/01-synthesis.md`, inside the name of your second VS Code
  profile, there since the design commit. Reworded ("a second profile, for work") and the fix
  squashed into that change, so no commit keeps it; it was never pushed. The search now looks for
  the word on its own, not only inside the marketplace's name. Your private-words file should list
  it (Waiting on Phil).
- **2026-12-02 (Phase 3 end, an incident):** a check before the Phase 3 commit found a work
  repo's folder name in this file, in the Task 6 note on jj's work email; it had been there since
  Task 6. Neither the leak check (private-words isn't written yet) nor a review caught it.
  Reworded, and the fix squashed into the Task 6 change, so no commit keeps the name; it was
  never pushed. Writing private-words (Waiting on Phil) lets the leak check catch the next one.
- **2026-12-02 (Phase 3 end):** the decision record's Decision column says "Built (Task N)" for
  the 57 rows Tasks 9–17 built, phase 2's included; the lab rows wait for the lab.
- **2026-12-02 (Task 16):** yazi 26 writes the file in an opener as `%s`, not the `"$@"` the
  plan had, so the openers are `micro %s` and `shell --orphan 'code %s'`.
- **2026-12-02 (Task 16):** the markdown previewer is yazi's own piper plugin
  (`yazi-rs/plugins:piper`) running glow, the way piper's README shows; no separate glow
  plugin. glow's style follows the terminal's light or dark mode, or macOS's when the terminal
  doesn't say.
- **2026-12-02 (Task 16):** `config/yazi/package.toml` has no comments: `ya pkg` rewrites it on
  every `add`, `install` and `upgrade`. It writes through the link, so the link survives.
- **2026-12-02 (Task 16):** micro's `bindings.json` adds no keys; the defaults stay, as the plan
  says. The keys tmux takes from micro are a lab question (Waiting on Phil, Task 13).
- **2026-12-02 (Task 15):** jj already knows how to run VS Code as a merge tool, so
  `ui.merge-editor = "vscode"` needed no definition.
- **2026-12-02 (Phase 1 end):** the Decision column of the decision record now says
  "Built (Task N)" for each row Phase 1 built.
- **2026-12-03 (after Task 22):** the Brewfile is split in two, at Phil's request ("why is the
  Brewfile so bloated?"). The repo's Brewfile is hand-edited and lists only what the setup uses,
  plus docker, docker-compose and colima, which Phil chose to share. The `docker` client was
  added: colima needs it, and this Mac had none. Everything else installed goes in
  `~/.config/local-overrides/Brewfile`, which `capture` writes: the dump minus the repo's
  entries. `brew:install` and `brew:audit` join the two files. nvm and direnv came out of the
  zsh files: mise manages node and per-folder settings, and no repo here has a `.envrc` or
  `.nvmrc`. Nothing was uninstalled; Homebrew's node, bun, nvm, iTerm2 and the rest stay
  installed, listed in the local Brewfile, until Phil says to remove them (Task 25).

- **2026-12-04:** the jj skill no longer lets an agent undo through the op log at all (no
  `jj undo`, `jj op restore` or `jj op revert`), and says what jj is for here. A coworker's
  experience: nearly every workspace problem they hit was an agent assuming it owned the op
  log, running `jj undo`, and undoing another agent's operation in a different workspace, since
  every workspace shares one log. The old rule allowed an undo when the agent looked alone, but
  another agent can start between the check and the undo. Agents now fix forward (`jj restore`,
  `abandon`, `rebase`, `squash`, the old content from `jj evolog`) and ask Phil when they can't.
  The coworker's view, kept as the reason to use jj: workspaces are great and jj greater, but
  the real benefit is rebasing and branch management, not the op log.

## Work check

Phil runs these after every phase (kickoff section 5).

| Phase | utilbox | second remote-box helper | claude-login | VS Code Remote | work repo tasks | client `git fetch` |
|---|---|---|---|---|---|---|
| 1 | defined in a new shell; not run (Phil) | not run (Phil) | defined in a new shell; not run (Phil) | not run (Phil) | ✓ the work repo's `mise tasks ls` lists its tasks (Claude) | ✓ `git ls-remote` reaches both work remotes (Claude) |
| 2 | | | | | | |
| 3 | defined in a new shell; not run (Phil) | not run (Phil) | defined in a new shell; not run (Phil) | not run (Phil) | ✓ the work repo's `mise tasks ls` lists its tasks (Claude) | ✗ `git ls-remote` over https hung in both work repos; see the keychain note in Waiting on Phil |
| 4 | defined in a new shell; not run (Phil) | not run (Phil) | defined in a new shell; not run (Phil) | not run (Phil) | ✓ the three repos with a `mise.toml` list their tasks (Claude) | ✗ `git ls-remote` got no answer in 15 seconds in both work repos (the keychain dialog, still), and failed in a third repo (exit 128) (Claude). 2026-12-03: after Always Allow, ✓ both work repos reach their remote; the third repo's ssh remote times out: this network blocks ssh to GitHub (see Waiting on Phil) |
| 5 | | | | | | |
| 6 | | | | | | |
| 7 | | | | | | |

## Known issues

- **The 🔴 flag doesn't appear for some Claudes (found 2026-12-03, coaching session).** Claude
  Code (2.1.336) can hand a new interactive session to a pre-started helper,
  `claude bg-spare --bg-spare /tmp/cc-daemon-<uid>/…/spare/….claim.sock`, and that helper runs
  the session's hooks. It wasn't started inside tmux, so the hooks get no `TMUX` and no
  `TMUX_PANE`; `tmux-flag-on-stop.sh` (and `tmux-flag-attention.sh`) see "not in a tmux pane"
  and quit, so no 🔴. Restarting that Claude didn't help (the same helper ran it). A Claude
  started without the helper (`claude -p`, or this coaching session on 2.1.335) flags fine.
  Clearing the flag (going to the window) works. How it was found: a temporary `set -x` trace
  in the Stop hook logged `pane=none tmux_set=` and the helper as the hook's parent; the trace
  is removed. Fix to try first: a Claude Code setting that turns the spare helper off, so hooks
  run from the pane's own Claude again. Fallback: have the hooks find their pane without
  `TMUX_PANE` (for example from the hook's `cwd`, matched to a pane running Claude), which can
  pick wrong when two Claudes share a folder.
- **Partly resolved 2026-12-08:** the local `claude-settings.json` has
  `"sandbox": {"excludedCommands": ["tmux *"]}`, so a command that starts with `tmux` runs
  outside the sandbox from the first try (tested in `.superpowers/run/51.sh`). Every tmux command
  still goes through the permission check: allow rules for the read-only ones were added and taken
  out the same day, because tmux's own `\;` chains any command onto an allowed one
  (`tmux list-sessions \; run-shell …` ran the run-shell on a throwaway server). Scripts that call
  tmux inside them still run sandboxed and still need it off. Design:
  `docs/superpowers/specs/2026-12-08-tmux-without-prompts-design.md`. The original note:
  **Claude can't reach the tmux server inside its sandbox (found 2026-12-03).** On this Mac the
  sandbox is forced on by settings Phil can't change, and it blocks tmux's socket
  (`/private/tmp/tmux-502/`), so every tmux command Claude runs (`list-sessions`, `send-keys`,
  `capture-pane`, `new-session`) needs the sandbox off and a permission check. Decision: keep
  the sandbox here and work within it. On a Mac without a forced sandbox, revisit: allow tmux's
  socket folder in the sandbox settings so Claude can manage its own sessions, knowing that
  anything that reaches the socket can type into every session.

## Notes for the next session

- **Task 23 (`keys:check`), from Task 12:** KEYS.md writes tmux's mouse bindings as `drag`,
  `click`, `double-click` and `triple-click` (MouseDragEnd1Pane, MouseDown1Pane,
  DoubleClick1Pane and TripleClick1Pane, in the copy-mode, copy-mode-vi and root tables), and
  `wheel` for tmux's default scrolling. The plugin keys (`prefix I`, `prefix U`,
  `prefix Alt+u`, `prefix Ctrl+s`, `prefix Ctrl+r`) are listed as `mine`. `prefix s` is
  `default`: the config's `choose-tree -Zs` is tmux's own binding. kitty's `Shift+drag` and
  VS Code's defaults are rows that nothing in the repo binds.
