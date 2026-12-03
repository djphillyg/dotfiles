#!/bin/bash
# tmux-flag-attention.sh: Claude Code's Notification hook. claude/settings.json runs it when Claude
# asks for permission or needs your input. It puts a 🔴 at the front of the name of the tmux window
# this Claude runs in, so you see it in the window list and, with the session's name, in the
# status bar of any session. Going to the window, or typing to Claude, takes it off again
# (~/.config/tmux/tmux-clear-flag.sh). Outside tmux it does nothing. Ported from Setup A's dotfiles.

FLAG="🔴" # the mark; tmux-clear-flag.sh and tmux-attention-summary.sh look for the same one

[ -n "${TMUX_PANE:-}" ] || exit 0         # not in a tmux pane: nothing to flag
command -v tmux >/dev/null 2>&1 || exit 0 # no tmux to ask

# The window this Claude's pane is in, as session:index, and the window's name now.
target=$(tmux display-message -p -t "$TMUX_PANE" '#{session_name}:#{window_index}' 2>/dev/null) || exit 0
current_name=$(tmux display-message -p -t "$target" '#{window_name}' 2>/dev/null) || exit 0

case "$current_name" in
  "$FLAG"*) ;; # flagged already: leave it
  *)
    # Renaming a window turns tmux's own naming of it (automatic-rename) off, and it would stay
    # off after the flag comes off. So note whether it was on, for tmux-clear-flag.sh to put back.
    prev_auto=$(tmux display-message -p -t "$target" '#{automatic-rename}' 2>/dev/null)
    tmux set-option -w -t "$target" @flag-prev-auto "$prev_auto" 2>/dev/null
    tmux rename-window -t "$target" "${FLAG}${current_name}" 2>/dev/null
    ;;
esac
exit 0 # never report a failure to Claude: a missed flag isn't worth an error on screen
