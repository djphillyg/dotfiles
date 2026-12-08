# kitty's tab keys drive tmux windows

Approved by Phil 2026-12-08: "when i command+t … it should add another window like we do with
prefix+c".

## Why

Two kitty tabs ended up showing one tmux session (`wt open` and `prefix s` move the tab you're
in to another session; a second tab already on it mirrors it). Clicking between them showed the
same thing. Phil thinks in tmux windows, so kitty's tab keys should make and pick tmux windows.

## Approaches

- **kitty keys send the tmux prefix plus tmux's key (picked):** `cmd+t` → `prefix c` (new window,
  same folder), `cmd+w` → `prefix &` (close the window, after asking), `cmd+1…9` → `prefix 1…9`.
  One kitty window; its tab bar stays hidden (kitty shows it only with two or more tabs).
- **Keep kitty tabs, stop the mirroring with grouped sessions:** rejected; more moving parts,
  and it keeps two kinds of tab.

## Design

`config/kitty/kitty.conf`: `map cmd+t send_text all \x00c` (Ctrl+Space is the byte \x00),
`map cmd+w send_text all \x00&`, `map cmd+1 send_text all \x001` … `cmd+9`. `cmd+n` stays a new
kitty window (its own session). KEYS.md rows and "Learning now"; LEARNING.md `- swapped:`.
A kitty window without tmux (TMUX_AUTOSTART=off) would type the bytes: accepted, it's rare.
