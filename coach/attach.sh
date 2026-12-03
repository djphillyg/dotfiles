#!/bin/bash
# coach/attach.sh: what the coaching kitty window runs: it joins the practice tmux server's
# session. `mise run coach` starts the server first; closing the window leaves it running.
tmux="$(command -v tmux || echo /opt/homebrew/bin/tmux)" # kitty opened from the Dock may have a short PATH
exec "$tmux" -u -L coach attach -t coach                   # -u: draw UTF-8 (the 🔴) even if kitty set no locale
