# ~/.config/local-overrides/

This folder holds everything specific to this Mac or to a client: identities, hosts, work helpers.
It is never in the dotfiles repo. To move to a new Mac, copy this one folder (make ssh keys
fresh on each Mac).

`mise run local:init` makes it from the templates in the repo's `local-overrides.example/`. It
never overwrites a file that's already here. `mise run local` checks that each file is in effect.

Every template starts with its settings commented out, so a fresh copy changes nothing. Uncomment
and fill in what you need.

| File | What it's for | Read by | Takes effect |
|---|---|---|---|
| `zshrc` | shell lines for this Mac or client: aliases, work helpers, exports | the last line of `~/.zshrc` | every new shell |
| `gitconfig` | your git name and email, and client-specific git settings | the last `[include]` in `~/.config/git/config` | every git command |
| `jj.toml` | your jj name and email (jj doesn't read git's) | the link `~/.config/jj/conf.d/local.toml` | every jj command |
| `ssh_config` | hosts you connect to | the `Include` in `~/.ssh/config` | every ssh connection |
| `tmux.conf` | tmux settings for this Mac only | the last line of tmux.conf, after the plugins | tmux start, or `prefix r` |
| `claude-settings.json` | Claude Code settings for this Mac or client | `mise run claude:settings`, which merges it into `~/.claude/settings.json` | when that task runs |
| `CLAUDE.md` | instructions for Claude about this Mac or client | the `@` import at the end of `~/.claude/CLAUDE.md` | every Claude session |
| `mise.toml` | global mise settings and tools for this Mac only (mode 600) | the link `~/.config/mise/config.local.toml` | every mise command |
| `Brewfile` | Homebrew programs and apps for this Mac only, beyond the repo's Brewfile; `mise run capture` writes it | `mise run brew:install` and `brew:audit`, which join it to the repo's | when those tasks run |
| `skills/<name>/` | Claude skills for this Mac or client only | `mise run local:init`, which links each into `~/.claude/skills/` | every Claude session |

Two lines are live from the start, and both are markers: `export LOCAL_OVERRIDES_ZSH=1` in
`zshrc` and `set -g @local_overrides 1` in `tmux.conf`. They let `mise run local` see that each
file is loaded. Leave them in.

`claude-settings.json` starts as `{}`. JSON can't hold comments, so this table is its
explanation: add the same keys as in Claude Code's `settings.json`, and `claude:settings` merges
them over the repo's settings.

Keys (API tokens) don't go in any of these files. Use `mise run secret:add NAME`.
