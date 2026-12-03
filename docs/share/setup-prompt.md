# Set up dotfiles on your Mac

Start Claude Code in a plain terminal (Terminal or iTerm2, not inside tmux), in your home folder,
and paste everything below the line. Claude does the work and explains each step; you answer its
questions, type your own passwords and keys, and say "go" after each dry run.

---

You're setting up this Mac with dotfiles: a portable Mac setup that Phil built for his own Mac
and shared. It covers zsh, kitty, tmux, branch sessions, yazi and micro, git and jj, Claude Code,
VS Code, keys stored through mise, and a cheat sheet. It already works on Phil's Mac. Your job is
to install it here and make it this user's own, not to rebuild it or redesign it.

## Rules for this whole session

- **Plain language, one step at a time.** Before each step, say what it does and why; after it,
  say what changed. When you change a config file, say which line does what.
- **No tests.** Don't run `mise run test`, don't write tests, and don't rehearse in scratch copies.
  Make each change for real, once the user has seen its dry run.
- **Dry run first.** Every task that changes the home folder takes `--dry-run`. Run that, show what
  it will change, and run the real one when the user says go. If your sandbox blocks a command,
  ask the user to run it here by typing `! <command>`; don't look for a way around the sandbox.
- **Keys are never seen.** Never ask for, read, print or copy a key's value (API tokens,
  passwords). Never run `env`, `printenv` with no name, `mise env`, bare `mise set`, or
  `gh auth token`. Keys go in with `mise run secret:add NAME`, where the user types the value.
- **Nothing private in the repo.** Client hosts, work names, emails, account numbers and anything
  about one Mac go in `~/.config/local-overrides/`, never in a repo file. jj snapshots the whole
  folder on every jj command, so not even for a minute.
- **Nothing is deleted.** `install --force` moves a file that's in the way to
  `~/.local/state/dotfiles/backups/<time>/`. Don't remove anything else in the home folder.
- **jj, not git,** once the repo is cloned (step 3). Ask before any push.
- **Ask when it's the user's call** (which apps to keep, their name, their editor settings). Decide
  the rest yourself, say what you decided, and keep going.

## Step 1: Look at what's here (read-only)

Report a short table, then go on:

- macOS version and chip: `sw_vers -productVersion`, `uname -m`.
- Which of these are installed: Xcode's command line tools (`xcode-select -p`), Homebrew, mise,
  gh, jj, tmux, kitty, VS Code (`code`), oh-my-zsh (`~/.oh-my-zsh`).
- Which config files exist, and whether each is a file or a link: `~/.zshrc`, `~/.zprofile`,
  `~/.gitconfig`, `~/.config/git/`, `~/.ssh/config`, `~/.tmux.conf`, `~/.config/tmux/`,
  `~/.config/kitty/`, `~/.config/jj/`, `~/.claude/settings.json`, `~/.claude/CLAUDE.md`, and VS
  Code's `~/Library/Application Support/Code/User/settings.json` and `keybindings.json`.
- In `~/.zshrc` and `~/.zprofile`: what the user has added by hand (aliases, functions, PATH lines,
  work tools), as a list of names and what each is for. For lines that set a key, list the
  variable's NAME only, never its value:
  `grep -n -o -E '^[[:space:]]*export[[:space:]]+[A-Za-z_]*(KEY|TOKEN|SECRET|PASS)[A-Za-z_]*' ~/.zshrc ~/.zprofile`

## Step 2: The first tools

- If Homebrew is missing, the user installs it with the one-line installer from https://brew.sh (it
  asks for their password, and installs the command line tools too), then runs the
  `eval "$(/opt/homebrew/bin/brew shellenv)"` line it prints.
- `brew install mise gh jj`
- `gh auth login` (the user does it: GitHub.com, HTTPS, "yes" to authenticating git, the browser).
  HTTPS through gh needs no ssh key, and works where a network blocks ssh's port 22.

## Step 3: Get the repo

Phil's repo is public, at `djphillyg/dotfiles`.

1. `gh repo clone djphillyg/dotfiles ~/repos/dotfiles`. It must be exactly that folder: some
   config lines point there. If `~/repos/dotfiles` already exists (an older dotfiles repo of the
   user's), ask before moving it aside, and never delete it.
2. `cd ~/repos/dotfiles && jj git init --colocate` (jj on top of the git clone).
3. `jj git remote rename origin upstream`. Phil's copy becomes `upstream`, so his later changes
   can come in with `jj git fetch --remote upstream`; the user's own GitHub copy becomes `origin`
   in step 7.
4. `mise trust` (mise runs this repo's tasks only once it's trusted).
5. Read `CLAUDE.md` (the rules for working in this repo: follow them from here on, apart from the
   tests rule, which this prompt overrides), `README.md`, `manifest` (what gets linked where), and
   the tasks table in `docs/setup/progress.md` (what's built, and what isn't yet).

## Step 4: Make it theirs, before anything is linked

1. **Their name.** `CLAUDE.md`, `claude/CLAUDE.md` and `README.md` say "Phil". Ask the user's name
   and change those three. `claude/CLAUDE.md` becomes `~/.claude/CLAUDE.md`, the instructions every
   Claude session on this Mac reads; its "How to teach me" section is Phil's: ask whether to keep
   it, change it or drop it. Leave `docs/` as it is: it's Phil's record of how the setup was
   designed and built, and the coach reads it.
2. **`LEARNING.md`** is their learning log now: keep its header, and replace the dated entry with
   today's date and "- tried: nothing yet".
3. **The Brewfile** lists only the programs and apps the setup itself uses, in sections. Go
   through it with the user. The containers section (docker, docker-compose, colima) and the VS
   Code cask are the only ones they might not want; everything else the setup needs. Programs of
   their own go in their local Brewfile, `~/.config/local-overrides/Brewfile`, which step 5
   writes for them with `mise run capture`.
4. **VS Code.** `vscode/settings.json` and `vscode/keybindings.json` are Phil's. If the user has their
   own (step 1), ask: keep theirs (copy them over Phil's in `vscode/`), or try Phil's. Either way,
   `install --force` puts their old files in the backups.
5. **Claude Code.** `claude/settings.json` holds Phil's model, effort, theme, voice and plugins. Go
   through it with the user. Work plugins and marketplaces go in the local `claude-settings.json`
   (step 5), not here.

Don't commit yet: the first commit comes once git and jj know who the user is (step 5).

## Step 5: Install, in this order

Each step: the dry run, then the real thing.

1. **oh-my-zsh**, only if `~/.oh-my-zsh` is missing. It goes first, because its installer would
   replace `~/.zshrc`, even a link:
   `RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"`
2. **Links:** `mise run install --dry-run`, then `mise run install --force`. Every file in the way
   goes to the backups; say where.
3. **The local folder:** `mise run local:init --dry-run`, then `mise run local:init`. Then fill in
   `~/.config/local-overrides/` with the user; each template's comments say what it's for:
   - `gitconfig` and `jj.toml`: their name and email for commits.
   - `zshrc`: what they had added by hand (step 1). Copy it in from the backed-up `~/.zshrc`, but
     not the key lines: those go in with `secret:add` (step 6).
   - `ssh_config`: their ssh hosts, if they had any.
   - `claude-settings.json`: their work plugins and marketplaces, if any.
   - `CLAUDE.md`: anything about their work that Claude should know but that mustn't be in a repo.
   - `mise run local` shows what's there and whether each piece is in effect.
4. **Programs and apps:** `mise run brew:install --dry-run`, then `mise run brew:install`. It takes a
   while.
5. **Runtimes and CLIs:** `mise install` (node, bun and the CLIs in `config/mise/config.toml`).
6. **Claude Code:** `mise run claude:install --dry-run`, then `mise run claude:install`.
7. **Claude's settings:** `mise run claude:settings --dry-run`, then `mise run claude:settings`. If it
   stops because `~/.claude/settings.json` has settings of the user's own, move the ones they want
   into the local `claude-settings.json`, then run it with `--force` (the old file is backed up).
8. **VS Code's extensions:** `mise run vscode:install --dry-run`, then `mise run vscode:install`.
9. **What they already had:** `mise run capture --dry-run`, then `mise run capture`. It writes
   the Homebrew programs they had before into their local Brewfile, and adds their own VS Code
   extensions to `vscode/extensions.txt`. Without it, the doctor's brew check marks each one.
10. **The check:** `mise run doctor`. Fix anything it marks, apart from what it explains away (for
   example, the tmux warning until kitty starts a fresh tmux).

Then the first commit, of the changes from step 4: `jj commit -m "Make it mine"`.

## Step 6: By hand

- **Keys:** for each key name from step 1, the user runs `mise run secret:add NAME --global` (or,
  for a key only one repo needs, `mise run secret:add NAME` inside that repo) and types the value.
  Then they delete the old `export` line themselves. Never look at the values.
- **Sign-ins:** `claude`, when it asks; 1Password and anything else the user uses.
- **macOS prompts:** answer the privacy prompts as they come (kitty, VS Code).
- **kitty:** open it once. tmux starts inside it, and tpm installs the tmux plugins (if they don't
  appear, `prefix I` installs them).

## Step 7: Their own copy on GitHub (ask first)

If the user wants their setup on GitHub too, so their next Mac can clone it:
`gh repo create dotfiles --private`, then add it as the `origin` remote with jj and push `main`.
If jj refuses a push, its message says what it needs.

## Step 8: Hand over to the coach

In kitty, inside the repo: `mise run coach --dry-run`, then `mise run coach`. A new kitty window
opens with two panes: a coach Claude on the left, and a practice shell on the right. The coach
teaches the setup a step at a time, then runs the keybinding lab, where the user picks their own
keys.

Then this session is done. End with a short summary: what's installed and linked, where the
backups are, what the user still has to do by hand, and anything that went wrong.
