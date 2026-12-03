#!/bin/bash
# tmux-flag-on-stop.sh: Claude Code's Stop hook. claude/settings.json runs it when Claude finishes
# its turn. After DELAY seconds it flags the window (tmux-flag-attention.sh, beside this file),
# unless by then you're looking at the window or have sent Claude another prompt. It returns at
# once: the wait runs in the background, so Claude never waits for it. Outside tmux it does
# nothing. Ported from Setup A's dotfiles.

DELAY=3 # seconds to wait before flagging

[ -n "${TMUX_PANE:-}" ] || exit 0         # not in a tmux pane: nothing to flag
command -v tmux >/dev/null 2>&1 || exit 0 # no tmux to ask

# The window this Claude's pane is in, as session:index.
target=$(tmux display-message -p -t "$TMUX_PANE" '#{session_name}:#{window_index}' 2>/dev/null) || exit 0

# A ticket for this run, kept on the window as @claude-stop. Going to the window or sending a
# prompt (tmux-clear-flag.sh, which tmux-clear-attention.sh calls) deletes it, and that cancels
# this run. A newer Stop replaces it, and that cancels this run too.
token="$$-$(date +%s)"
tmux set-option -w -t "$target" @claude-stop "$token" 2>/dev/null

flag="$(dirname "$0")/tmux-flag-attention.sh"
(
  sleep "$DELAY"
  [ "$(tmux show-options -w -v -t "$target" @claude-stop 2>/dev/null)" = "$token" ] || exit 0 # cancelled
  tmux set-option -w -t "$target" -u @claude-stop 2>/dev/null
  # 1 if the window is the current one in its session and someone has that session open.
  viewed=$(tmux display-message -p -t "$target" '#{&&:#{window_active},#{session_attached}}' 2>/dev/null)
  [ "$viewed" = "1" ] && exit 0 # you're looking at it: no flag needed
  TMUX_PANE="$TMUX_PANE" "$flag"
) </dev/null >/dev/null 2>&1 & # in the background, with no output Claude could wait on
exit 0
