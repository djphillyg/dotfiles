#!/bin/bash
# tmux-attention-summary.sh: what the status bar shows about waiting Claudes (tmux.conf's
# status-right runs it every few seconds). It prints 🔴 and the name of each session that has a
# flagged window, e.g. "🔴app,docs" and two spaces before the time; with nothing flagged it
# prints nothing, so the bar shows no gap. Ported from Setup A's dotfiles.

FLAG="🔴" # the mark ~/.config/claude/hooks/tmux-flag-attention.sh adds

# Every window in every session as "session<TAB>window name"; keep the sessions whose window name
# starts with the flag, each once.
flagged=$(tmux list-windows -a -F '#{session_name}	#{window_name}' 2>/dev/null \
  | awk -F'\t' -v flag="$FLAG" 'index($2, flag) == 1 { print $1 }' \
  | sort -u)

[ -n "$flagged" ] || exit 0

echo "${FLAG}$(echo "$flagged" | paste -sd, -)  " # the names joined by commas, then the gap
