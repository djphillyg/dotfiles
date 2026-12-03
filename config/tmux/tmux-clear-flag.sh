#!/bin/bash
# tmux-clear-flag.sh <session:index>: takes the 🔴 (from ~/.config/claude/hooks/
# tmux-flag-attention.sh) off that window's name, and cancels a pending flag from
# tmux-flag-on-stop.sh. tmux.conf runs it when you go to a window or switch session; the Claude
# hook tmux-clear-attention.sh runs it when you send a prompt. Ported from Setup A's dotfiles.

FLAG="🔴" # the mark tmux-flag-attention.sh adds

target="${1:-}"
[ -n "$target" ] || exit 0
tmux set-option -w -t "$target" -u @claude-stop 2>/dev/null # cancel a pending flag

current_name=$(tmux display-message -p -t "$target" '#{window_name}' 2>/dev/null) || exit 0

case "$current_name" in
  "$FLAG"*)
    tmux rename-window -t "$target" "${current_name#"$FLAG"}" 2>/dev/null # the name without the 🔴
    # Flagging renamed the window, which turned tmux's own naming of it off. If tmux was naming
    # it before, hand it back (unset, so the window follows the global setting again).
    prev_auto=$(tmux show-options -w -v -t "$target" @flag-prev-auto 2>/dev/null)
    if [ "$prev_auto" = "1" ]; then
      tmux set-option -w -t "$target" -u automatic-rename 2>/dev/null
    fi
    tmux set-option -w -t "$target" -u @flag-prev-auto 2>/dev/null
    ;;
esac
exit 0
