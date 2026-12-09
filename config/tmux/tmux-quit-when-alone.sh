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
#
# kill-server's hang-up signal reaches only each pane's own process group. A program that moved
# to a group of its own (a dev server or helper Claude starts, `claude daemon`) would never get
# it and run on with nothing attached. So this lists every pane's program and everything under
# it first, and after kill-server stops whatever on that list is still running.
# (`awake`'s caffeinate isn't on the list: it leaves its parent when it starts, on purpose.)

# tmux stops its own background jobs as it shuts down, and this script is one (run-shell -b),
# so without this, kill-server below would end it before it stops the leftovers.
trap '' HUP TERM # ignore the hang-up and stop signals tmux sends it

sleep 1 # kitty quitting closes all its windows at once: let every one of them go first

clients=$(tmux list-clients 2>/dev/null | wc -l | tr -d ' ') # how many windows still show tmux
[ "$clients" = 0 ] || exit 0                                # one is left: kitty is still open

save=~/.config/tmux/plugins/tmux-resurrect/scripts/save.sh
if [ -x "$save" ]; then "$save" quiet; fi # a last snapshot, for prefix Ctrl+r later

# Remember the folder you were last in, so the next kitty starts there (zsh/tmux-start.zsh reads
# it). session_activity is when you last typed in a session; its active pane's folder is the one.
state="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles" # the repo's state folder, outside the repo
last=$(tmux list-sessions -F '#{session_activity} #{pane_current_path}' 2>/dev/null \
         | sort -rn | head -1 | cut -d' ' -f2-) # newest session first; keep only its folder
if [ -n "$last" ]; then mkdir -p "$state" && printf '%s\n' "$last" >"$state/last-dir"; fi

# Every pane's program and all that it started, children's children too, as PIDs.
# awk reads each process's parent from ps, starts from the pane PIDs, and keeps adding any
# process whose parent is already on the list until no more are added.
panes=$(tmux list-panes -a -F '#{pane_pid}' 2>/dev/null | tr '\n' ' ') # each pane's program
family=$(ps -axo pid=,ppid= | awk -v roots="$panes" '
  BEGIN { n = split(roots, r, " "); for (i = 1; i <= n; i++) keep[r[i]] = 1 }
  { parent[$1] = $2 }
  END {
    grew = 1
    while (grew) { grew = 0; for (p in parent) if (!(p in keep) && (parent[p] in keep)) { keep[p] = 1; grew = 1 } }
    for (p in keep) print p
  }')

tmux kill-server # end every session; their programs get the hang-up signal and exit

# left: the PIDs on that list that are still running.
left() { for p in $family; do kill -0 "$p" 2>/dev/null && echo "$p"; done; }
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -z "$(left)" ] && exit 0; sleep 0.2; done # 2s to end on their own
# shellcheck disable=SC2046 # $(left) is a list of PIDs: split on purpose, one argument each
kill -TERM $(left) 2>/dev/null # still running: ask them to stop (a program can tidy up on TERM)
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -z "$(left)" ] && exit 0; sleep 0.2; done # 2s more
# shellcheck disable=SC2046 # the same
kill -KILL $(left) 2>/dev/null # anything left now is stopped outright
exit 0
