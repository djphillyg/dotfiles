#!/bin/bash
# tmux-quit-when-alone.sh: tmux.conf runs it (in the background) every time a client leaves:
# a kitty window closing, kitty quitting, or `prefix d`. When no client is left, kitty has quit
# (kitty.conf's macos_quit_when_last_window_closed: closing the last window quits it), so this
# shuts tmux down: every session and every program in them ends, and nothing runs on in the
# background. The next kitty window starts a fresh tmux.
#
# Before it does, it saves the sessions (tmux-resurrect), so `prefix Ctrl+r` in a later tmux can
# still bring the last layout back by hand. Nothing restores it by itself (@continuum-restore is
# off in tmux.conf).
#
# A tmux that no client ever joined (sessions a script or Claude starts with `new-session -d`
# while kitty is closed) isn't touched: this only runs when a client leaves.

sleep 1 # kitty quitting closes all its windows at once: let every one of them go first

clients=$(tmux list-clients 2>/dev/null | wc -l | tr -d ' ') # how many windows still show tmux
[ "$clients" = 0 ] || exit 0                                # one is left: kitty is still open

save=~/.config/tmux/plugins/tmux-resurrect/scripts/save.sh
if [ -x "$save" ]; then "$save" quiet; fi # a last snapshot, for prefix Ctrl+r later

tmux kill-server # end every session; their programs get the hang-up signal and exit
