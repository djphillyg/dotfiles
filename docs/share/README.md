# Sharing this setup

How to give someone else this setup, with a coach to teach it to them.

- **`setup-prompt.md`** is what they paste into Claude Code on their own Mac. Their Claude installs
  this repo, makes it theirs (their name, their apps, their editor settings, their keys), and ends
  by opening the coach. No tests: each step is a dry run, then the real thing.
- **`mise run coach`** opens the coach: a new kitty window with a coach Claude on the left and a
  practice shell on the right, on a tmux server of its own. `coach/prompt.md` is the coach's
  brief; it teaches the basics from `KEYS.md`, then the keybinding lab (Task 13).

## Before you send it

1. **Push, with `main` at the finished work.** They clone `main`, so it needs everything. The repo
   is public, so anyone can clone it; nothing private goes in it (`mise run doctor` checks).
   The public copy is `djphillyg/dotfiles`, published as one clean commit; the private
   `djphillyg/config-files` keeps the full build history.
2. **Send them the repo's link.** The README's "Start here" section walks them through the rest:
   start Claude Code, paste `setup-prompt.md`, then the coach.

## What they won't get

- Your local folder (`~/.config/local-overrides/`): your identity, ssh hosts, work helpers
  (`utilbox`, `claude-login`), work plugins and keys. If they need a work helper, send it to them
  yourself; it goes in their own local folder.
- The parts that aren't built yet (Tasks 23 to 26 in `docs/setup/progress.md`). When you build
  them, they can bring them in with `jj git fetch --remote upstream`, then rebase their own
  commits onto `main@upstream`.
