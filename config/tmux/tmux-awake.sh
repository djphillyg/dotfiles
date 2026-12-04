#!/bin/bash
# tmux-awake.sh: keep the Mac and its screen awake for 12 hours, so a browser (or anything else)
# keeps running with the screen on. The shell's `awake` command (zsh/30-aliases.zsh) and tmux's
# `prefix A` both run it.
#
#   awake          start 12 hours from now (if one is already running, it starts over)
#   awake off      stop now; the Mac sleeps on its usual schedule again
#   awake status   say whether it's on
#   awake toggle   on if off, off if on (what prefix A does)
#
# It runs macOS's own `caffeinate`: -d keeps the screen on, -i keeps the Mac from going to sleep,
# -t 43200 stops it after 43200 seconds (12 hours). It runs in the background, apart from this
# shell, so closing the terminal or tmux doesn't stop it. Closing the laptop lid still sleeps.
set -u

seconds=43200                                  # 12 hours; change this to change how long
match="caffeinate -d -i -t $seconds"           # how this script finds the one it started

running() { pgrep -f "$match" >/dev/null; }    # true if one is on

start() {
  pkill -f "$match" 2>/dev/null                # stop an old one, so the 12 hours start over
  nohup caffeinate -d -i -t "$seconds" >/dev/null 2>&1 &   # nohup: keep going after the shell exits
  echo "awake: screen on until $(date -v+"${seconds}"S '+%a %H:%M')"
}

stop() {
  if pkill -f "$match" 2>/dev/null; then echo "awake: off"; else echo "awake: wasn't on"; fi
}

case "${1:-on}" in
  on)     start ;;
  off)    stop ;;
  status) if running; then echo "awake: on"; else echo "awake: off"; fi ;;
  toggle) if running; then stop; else start; fi ;;
  *)      echo "usage: awake [on|off|status|toggle]" >&2; exit 1 ;;
esac
