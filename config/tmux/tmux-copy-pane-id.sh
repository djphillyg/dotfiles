#!/bin/bash
# tmux-copy-pane-id.sh: `prefix y` runs it in a popup. It lists every pane on the tmux server,
# one per line, with its ID, where it is, what it runs and its description; you type to filter
# (fzf) and Enter copies the pane's ID (like %3) to the clipboard, to hand to a skill that
# watches a pane ("watch %3"). Esc closes it and copies nothing.
#
# A pane ID (%N) never changes or gets reused while the tmux server runs, even when panes are
# split, moved or closed around it; after a restart the numbering starts over.

# One line per pane, tab-separated: ID, session:window.pane, program, description. The
# description is the pane's own title, which Claude sets to what it's working on (tmux.conf's
# @pane-label, which leaves out a shell's default title), else the session's description
# (@desc, set with prefix D), so the panes of one session can still be told apart.
format='#{pane_id}	#{session_name}:#{window_index}.#{pane_index}	#{pane_current_command}	#{?#{E:@pane-label},#{E:@pane-label},#{@desc}}'

picked=$(tmux list-panes -a -F "$format" |
  column -t -s "$(printf '\t')" |                    # line the columns up
  fzf --prompt='copy a pane ID> ' --no-sort --reverse) || exit 0  # Esc: nothing picked

id=${picked%% *}                                      # the first word: the ID
[ -n "$id" ] || exit 0
printf '%s' "$id" | pbcopy                            # onto the Mac clipboard, no newline
tmux display-message "copied $id"                     # say so on the status line
