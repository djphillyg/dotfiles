# A right-click menu in yazi

Approved by Phil 2026-12-08 ("yes this is perfect"): he won't memorise yazi's keys and wants
to create, edit and manage files with the mouse, in the worktree layout's yazi pane.

## Approaches

- **tmux menu at the mouse (picked):** the same look as his tmux right-click menu, which he
  loves; each item presses the yazi key for him and shows it, so the menu teaches.
- **yazi's own pick list (`ya.which`):** rejected; it appears at the bottom and is chosen with
  keys, not clicks.

## Design

- `config/yazi/init.lua` (new; linked by `each config/yazi`): `Entity:click` reveals the
  clicked file on any left or right press, and no longer opens it on a right press (yazi's
  default does both). Left-click is unchanged.
- `config/tmux/tmux.conf`, the `MouseDown3Pane` binding: when `#{pane_current_command}` is
  `yazi`, select the pane, pass the click to yazi (`send-keys -M`, so it moves to that file),
  then `display-menu -x M -y M` titled with the file pane, items sending yazi keys to it:
  Open (Enter), Open in VS Code (O), New file… (a), New folder… (a, `/`, Home), Rename… (r),
  Copy (y), Cut (x), Paste here (p), Copy path (c c), Move to Trash (d), Find in this folder…
  (/), Show/hide hidden files (.), Up a folder (Left), All yazi keys (~), then Split right,
  Split down and Zoom. Anything else (Claude, shells, micro opened from yazi) keeps today's
  behaviour.
- KEYS.md: a `right-click` row in the yazi table and "Learning now"; LEARNING.md `- new:`.

## Checks

On a throwaway tmux server with the repo's config: yazi in a scratch folder; the init.lua
change means a right press doesn't open the file; the menu's key sequences create a file and
a folder (`new/`); `mise run install` dry run then real; `keys:check`; `prefix r`.
