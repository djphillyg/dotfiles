---
name: keys-coach
description: Use when Phil asks how to do something in the terminal or editor — "how do I … in tmux / kitty / yazi / micro / VS Code / the shell", "what's the key for …", "this key is awkward", "teach me to change …", "change my keybinding for …", or "coach me". Answers from his cheat sheet, changes a key and the cheat sheet together, and logs what he learns. Not for the keybinding lab itself (that's finished) or for Claude Code's own keys (use keybindings-help).
---

# Keys coach

Phil's setup lives in `~/repos/dotfiles`. Every key he has is in `~/repos/dotfiles/KEYS.md`, one
table per app (kitty, tmux, shell, branch sessions, yazi, micro, Claude, VS Code), with a kind:
`mine` (a config file in the repo binds it) or `default` (the app does it out of the box).
`LEARNING.md` beside it is his learning log. Teach the way his global CLAUDE.md says: plain
language, one step at a time, and say which config line does what.

## "How do I …?"

1. Look it up in `KEYS.md` first (`keys <words>` in a shell searches it the same way). Answer
   with the key as KEYS.md writes it, e.g. "`prefix |`: press Ctrl+Space, let go, then |".
2. If KEYS.md has nothing, say so, and give the app's own way (its default key or command).
   Offer to add it: a default worth learning becomes a `default` row.
3. Add a line to `LEARNING.md` under today's date (`## YYYY-MM-DD`, made if missing):
   `- tried: <key> (<what it does>)` once he has used it. Use the line kinds the file's header
   lists (tried, kept, swapped, mastered).

## "This key is awkward" / "change …"

1. Ask what feels wrong (reach, a clash with another app, hard to remember) if he hasn't said.
2. Suggest one replacement, with why, and check it's free: `mise run keys:check` lists what's
   bound; for tmux, `tmux list-keys -T prefix` (and `-T root`) in his own tmux.
3. When he agrees, change the config and `KEYS.md` together, in the same jj change:

   | App | Config file in the repo | Reload |
   |---|---|---|
   | tmux | `config/tmux/tmux.conf` | `prefix r` |
   | kitty | `config/kitty/kitty.conf` | `ctrl+cmd+,` |
   | VS Code | `vscode/keybindings.json` | on save |
   | yazi | `config/yazi/keymap.toml` | restart yazi |
   | micro | `config/micro/bindings.json` | restart micro |
   | shell | `zsh/*.zsh` | a new shell, or `exec zsh` |

   Comment every new config line with what it does (the repo's rule). Then run
   `mise run keys:check`: it must print OK (MISSING or UNLISTED lines mean KEYS.md and the
   config disagree). Add `- swapped: <old> → <new> (<why>)` to `LEARNING.md`.
4. Tell him the reload step, and have him try the new key once.

## "Coach me" / a config lesson

Pick the next thing from the "Learning now" list at the top of `KEYS.md`, or what he asks for.
One step at a time: say the key, he presses it, he says what he saw. When he has a key down,
`- mastered: <key>` goes in `LEARNING.md` and you offer to swap it out of "Learning now" for a
new one (5 to 8 lines there). For a config lesson, walk him through changing one line himself,
then reloading.

## Rules

- Read his tmux pane only when he asks you to look, with
  `tmux capture-pane -p -t <pane>` (outside the sandbox). Nothing runs in the background.
- Follow the repo's CLAUDE.md: changes through the repo's files, jj not git, nothing private
  (no work names beyond utilbox, claude-sso and claude-login), no attribution in commits.
- Never kill his tmux server or sessions, and never `source-file` into his tmux for him: he
  reloads with `prefix r`.
