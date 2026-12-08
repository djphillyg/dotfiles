# Jump to the next waiting Claude (improvement 2)

Approved by Phil 2026-12-08: "prefix j so it can jump to the next one".

## Why

A 🔴 only helps if getting to it is quick. Today you read the status bar's session names, then
pick the session in `prefix s`, then the window. Phil wants speed and fewer steps.

The flag itself works again: on Claude 2.1.339 a session's hooks see their own pane
(`.superpowers/run/54.sh`: `pane=%0`, run by the pane's own Claude, not the spare helper). The
known issue stays open until Phil sees a 🔴 in his everyday setup.

## Approaches

- **One key that jumps (picked):** `prefix j` goes to the next flagged window.
- **A picker of waiting Claudes:** rejected; `prefix s` already lists everything, and one key
  is faster.
- **Key:** `prefix j` (Phil's pick: free in tmux, nothing replaced) over `prefix !` (replaces
  tmux's break-pane).

## Design

- `config/tmux/tmux-next-flagged.sh`: lists every window in every session whose name starts with
  🔴 (the mark `tmux-flag-attention.sh` adds), in `list-windows -a` order, and switches the
  client to the first one after the current window, wrapping round. If none is flagged, it shows
  "no Claude is waiting" on the message line. Going there clears the flag through the existing
  `after-select-window` / `client-session-changed` hooks.
- `tmux.conf`: `bind j run-shell …` with a comment, beside `prefix y`.
- `KEYS.md`: a `prefix j` row in the tmux table, and in "Learning now" (improvement 4's rule).
- Linked by `mise run install` (`each config/tmux`), dry run first; `keys:check` must pass.

## Left to the builder

How the script names the current window (`display-message -p` with the client's session) and
how it passes the client to `switch-client` from `run-shell`.
