# dotfiles

Phil's portable Mac setup: packages, shell, kitty, tmux, branch sessions, editors, git and jj,
Claude Code, VS Code, secrets and a help layer. Every config file lives in this repo, and
`mise run install` links it into your home folder, following `manifest`.

> **Being built.** `docs/setup/progress.md` says which parts exist so far. The commands below are
> where it's headed.

## Start here: set this up on your own Mac

Claude does the setup with you, then a coach teaches you to use it. No tests; each step shows you
what it will change before it changes anything.

1. **Start Claude Code** in a plain terminal (Terminal or iTerm2, not inside tmux), in your home
   folder: `cd ~ && claude`. No Claude Code yet? Install it first:
   `curl -fsSL https://claude.ai/install.sh | bash`
2. **Paste the setup prompt.** Open [`docs/share/setup-prompt.md`](docs/share/setup-prompt.md)
   here on GitHub, copy everything below its line, and paste it into Claude. It checks your Mac,
   clones this repo, makes it yours (your name, your apps, your editor settings), installs
   everything a step at a time, and has you type in your own keys.
3. **Learn it with the coach.** At the end, Claude has you run `mise run coach` in kitty. A new
   window opens: a coach Claude on the left, your practice shell on the right. It teaches you the
   keys a step at a time, then runs the keybinding lab, where you pick your own.

To open the coach again later: `cd ~/repos/dotfiles && mise run coach`.

## A fresh Mac

1. Install Homebrew with the one-line installer from <https://brew.sh>. It installs Apple's
   command line tools as well.
2. `brew install mise`
3. Get GitHub access, then clone this repo to `~/repos/dotfiles`. A new Mac has no ssh key,
   so either run `gh auth login` and clone over HTTPS, or make the key and its ssh alias first.
4. `cd ~/repos/dotfiles && mise trust && mise run setup`

`setup` installs oh-my-zsh, shows `install --dry-run` and then installs, sets up the local folder,
installs the Brewfiles (the repo's and the local one), the global runtimes, Claude Code and VS
Code's extensions, writes Claude's settings, and ends with `doctor`.

### Then, by hand

- Sign in to 1Password.
- `gh auth login`
- Sign in to `claude`, and to AWS SSO through `claude-login`.
- Fill in the local folder, `~/.config/local-overrides/`: the git identity and the work helpers.
- Add keys with `mise run secret:add NAME`.
- Answer macOS's privacy prompts.
- Open kitty once, so tpm installs the tmux plugins.

## Every day

| Command | What it does |
|---|---|
| `mise run doctor` | checks that everything is linked, installed and in effect, and that nothing private is in the repo |
| `mise run local` | shows what's in the local folder and whether each piece is in effect |
| `mise run capture` | writes what this Mac has installed beyond the repo's Brewfile into `~/.config/local-overrides/Brewfile`, and rewrites `vscode/extensions.txt`; review with `jj diff --git`. The repo's Brewfile, the programs every Mac gets, is edited by hand |
| `mise run brew:audit` | lists what's installed but in neither Brewfile, and what's in one but not installed |
| `mise run claude:settings` | rewrites `~/.claude/settings.json` from `claude/settings.json` and the local `claude-settings.json`; it stops and names the keys if Claude or you changed the live file since |
| `keys` (or `mise run keys`) | search the cheat sheet: type "split down" to find the key |
| `mise run secret:add NAME` | stores a key for the current repo; you type the value, and it isn't shown. `--global` stores it for every folder; `--dry-run` names the files first |
| `mise run secret:ls` | lists the names of the keys stored for the current repo (`--global`: for every folder), never their values |
| `mise run secret:rm NAME` | removes a stored key |
| `wt new <branch>` | makes a worktree for a branch and opens its tmux session |
| `wt open <branch>` | opens the tmux session for a branch that already has a worktree |
| `mise run coach` | opens the coaching window: a coach Claude beside a practice shell, on a tmux of its own (`--dry-run` says what it'd start) |
| `mise run test` | runs this repo's own tests (shellcheck, then bats) |

### Someone else's Mac

`docs/share/` has a prompt that has Claude set this up on another person's Mac and make it theirs,
and says how to hand it over.

## Where backups go

When `mise run install --force` finds a real file or folder where a link should go, it moves the
original to `~/.local/state/dotfiles/backups/<YYYYmmdd-HHMMSS>/`, keeping its path relative to
your home folder. Nothing is deleted. To undo, move the file back from there.

## Client and machine details

Anything specific to a client or to this Mac (hosts, identities, work helpers) lives in
`~/.config/local-overrides/`, which is never in this repo. `mise run local` lists it.
