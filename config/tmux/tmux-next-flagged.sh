#!/bin/bash
# tmux-next-flagged.sh [client]: prefix j. Goes to the next window whose name starts with 🔴 (a
# Claude waiting on you; ~/.config/claude/hooks/tmux-flag-attention.sh adds the mark), in any
# session. "Next" means after the window you're in, in the order prefix s lists them (sessions by
# name, then window number), wrapping round to the start. Going there takes the flag off, through
# tmux.conf's after-select-window and client-session-changed hooks. With nothing flagged, the
# message line says so. tmux.conf passes the client (#{client_name}): a key's run-shell has no
# pane of its own, so the script acts on the kitty window you pressed the key in.

FLAG="🔴" # the mark tmux-flag-attention.sh adds

client="${1:-}"
copt=()                                  # "-c <client>" when we know the client
[ -n "$client" ] && copt=(-c "$client")

# The window you're in, as session:index. With a client, read it from the client list: display-message
# -c only says where to show a message, and would print the first session's window instead.
if [ -n "$client" ]; then
  here=$(tmux list-clients -F '#{client_name}	#{session_name}:#{window_index}' 2>/dev/null |
    awk -F'\t' -v c="$client" '$1 == c { print $2; exit }')
else
  here=$(tmux display-message -p '#{session_name}:#{window_index}' 2>/dev/null)
fi
[ -n "$here" ] || exit 0 # no such client: nothing to do

# Every window, one per line: "session:index<TAB>name", in prefix s order.
all=$(tmux list-windows -a -F '#{session_name}:#{window_index}	#{window_name}' 2>/dev/null)

# Walk the list twice over (so it wraps), start counting after "here", and take the first
# flagged window that isn't "here".
target=$(printf '%s\n%s\n' "$all" "$all" | awk -F'\t' -v here="$here" -v flag="$FLAG" '
  seen && $1 != here && index($2, flag) == 1 { print $1; exit }  # flagged, after here
  $1 == here { seen = 1 }                                         # from here on, look
')

if [ -n "$target" ]; then
  tmux switch-client "${copt[@]}" -t "$target"
else
  tmux display-message "${copt[@]}" "no other Claude is waiting"
fi
exit 0
