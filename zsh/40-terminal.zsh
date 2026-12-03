# 40-terminal.zsh: start tmux by itself in each new kitty window (and in iTerm2, until it's
# retired), and fix ssh in kitty.

# How a new window starts tmux. The keybinding lab (B9) picks one; this is the one line to change.
# It can also come from outside the shell, for example `env TMUX_AUTOSTART=off` in kitty.conf
# (the local zshrc loads after this file, so it's too late to set it there).
#   pickup  rejoin the session left most recently with no window on it; if none, as `new`
#           (the lab's pick, B9; dropped 2026-12-03: it hid old sessions in new windows)
#   new     a fresh session per window, starting in the folder you were last in (the default)
#   attach  every window joins one session, named main
#   off     never start tmux
: ${TMUX_AUTOSTART:=new}  # new: every kitty window or tab gets its own fresh session

# Only a person's new terminal window starts tmux, so all of these have to be true:
#   - the shell is interactive, with a terminal on both stdin and stdout (so a script's
#     `zsh -ic`, like `mise run local`'s check, never starts one)
#   - it's not inside tmux already
#   - it's kitty (KITTY_WINDOW_ID), or iTerm2 as before
#   - it's not VS Code's terminal (which has KITTY_WINDOW_ID when VS Code was opened from kitty)
#   - it's not a shell Claude Code started (CLAUDECODE)
# Not `exec`: quitting or detaching tmux drops you back to this shell. `tmux ls` and
# `tmux attach -t <name>` pick a detached session up again.
if [[ -o interactive && -t 0 && -t 1 && -z "$TMUX" && -z "${CLAUDECODE:-}" \
      && "$TERM_PROGRAM" != vscode \
      && ( -n "${KITTY_WINDOW_ID:-}" || "$TERM_PROGRAM" == iTerm.app ) ]] \
   && command -v tmux >/dev/null; then
  # pickup: the detached session (no kitty window showing it) used most recently, if any.
  # list-sessions gives "attached-count last-used name"; keep the 0s, newest first.
  if [[ "$TMUX_AUTOSTART" == pickup ]]; then
    _tmux_left=$(tmux list-sessions -F '#{session_attached} #{session_activity} #{session_name}' 2>/dev/null \
                   | awk '$1 == 0' | sort -k2 -rn | head -1 | cut -d' ' -f3-)  # its name, or empty
    if [[ -n "$_tmux_left" ]]; then
      tmux attach-session -t "=$_tmux_left"  # rejoin it (= means exactly this name)
      TMUX_AUTOSTART=done                    # so the case below starts nothing more
    else
      TMUX_AUTOSTART=new                     # nothing to pick up: start fresh, as `new` does
    fi
    unset _tmux_left
  fi
  case "$TMUX_AUTOSTART" in
    new)
      # Start where the previous window was. The terminal can't see inside tmux, so ask tmux:
      # the most recently used client's active pane is the window you just came from. `cd -q`
      # skips the chpwd hooks (direnv, mise) so this outer shell stays quiet; with no tmux
      # server yet, the session starts here.
      _tmux_last_dir=$(tmux list-clients -F '#{client_activity} #{pane_current_path}' 2>/dev/null \
                         | sort -rn | head -1 | cut -d' ' -f2-)  # the folder of the last-used pane
      [[ -d "$_tmux_last_dir" ]] && cd -q -- "$_tmux_last_dir"
      unset _tmux_last_dir
      tmux new-session -c "$PWD"   # a fresh session, in that folder
      ;;
    attach)
      tmux new-session -A -s main  # join the session named main, making it the first time
      ;;
  esac                             # off, or anything else: no tmux
fi

# ssh from kitty: kitty's terminal type, xterm-kitty, is missing on many remote machines, which
# then say "unknown terminal" and break full-screen programs. So inside kitty (and outside tmux,
# where TERM is tmux's own), ssh tells the remote machine it's xterm-256color, which every machine
# knows. The other fix is `kitten ssh`, which copies kitty's terminal type across instead.
if [[ "$TERM" == xterm-kitty ]]; then
  ssh() { TERM=xterm-256color command ssh "$@"; }  # `command` runs the real ssh, not this function
fi
