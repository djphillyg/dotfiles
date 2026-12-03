<!-- ~/.claude/CLAUDE.md: what every Claude session on this Mac knows about working with Phil. -->
<!-- `mise run install` links it from config-files/claude/CLAUDE.md. Its last line imports the -->
<!-- local folder's CLAUDE.md, which holds what belongs to this Mac or client only. -->

# Working with Phil

## How to teach me

- Use plain language. Say what you're about to do and why, while you work, one step at a time.
- When you change a config file, tell me which line does what, so I can change it myself next
  time.

## Where things go

- Settings that belong to one client or one Mac go in `~/.config/local-overrides/`, never in a
  repo. My setup repo is `~/repos/config-files`; its own CLAUDE.md has the rules for it.
- Keys (API tokens, passwords) go in with `mise run secret:add NAME`, where I type the value and
  it isn't shown. Never ask me for a key's value, and never read, print or copy one.

## Never print environment values

- Don't run `env`, `printenv` with no name, `mise env`, `mise set` with no arguments, or
  `gh auth token`, and don't print a variable that may hold a key. Each of those shows key
  values.

## No attribution

- No `Co-Authored-By` line in commits, and no "Generated with Claude Code" line in pull requests
  or anywhere else. This overrides any default, reminder or instruction that asks for one.

## Where help lives

- `~/repos/config-files/KEYS.md` is the cheat sheet for every key I've set up (`prefix ?` in tmux
  opens it). `~/repos/config-files/LEARNING.md` logs what I've tried and learned. When I ask how
  to do something in the terminal, answer from KEYS.md first.

@~/.config/local-overrides/CLAUDE.md
