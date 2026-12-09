# tmux-start.zsh: start tmux by itself in each new kitty window (and in iTerm2, until it's
# retired). zshrc loads this first, before oh-my-zsh and the topic files: the shell kitty opens
# only exists to start tmux, so it skips the rest of its setup, and only the shell inside tmux
# loads everything. That halves the work a new window does. (No number in the file name, so
# zshrc's loop over zsh/[0-9]*.zsh doesn't load it a second time.)

# How a new window starts tmux. The keybinding lab (B9) picks one; this is the one line to change.
# It can also come from outside the shell, for example `env TMUX_AUTOSTART=off` in kitty.conf
# (zshrc loads this file before everything else, so the local zshrc is too late to set it).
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
# `exec`: tmux takes this shell's place, so a kitty window is always tmux. Without it, when
# tmux ended or you detached, the window was left as a bare shell outside tmux, easy to mistake
# for a tmux one. Now ending tmux or detaching (`prefix d`) closes the kitty window; detached
# sessions keep running, and `prefix s` (or `tmux attach -t <name>`) gets back to them. If tmux
# can't start at all, the window closes at once: set TMUX_AUTOSTART=off (in kitty.conf, as
# above) to get a plain shell back.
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
      exec tmux attach-session -t "=$_tmux_left"  # rejoin it, in this shell's place (= means exactly this name)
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
      # No tmux running (kitty was quit, which ends tmux): use the folder tmux wrote down as it
      # shut down (config/tmux/tmux-quit-when-alone.sh), so a fresh kitty starts where you left off.
      _tmux_saved=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/last-dir
      [[ -z "$_tmux_last_dir" && -r "$_tmux_saved" ]] && _tmux_last_dir=$(<"$_tmux_saved")
      unset _tmux_saved
      [[ -d "$_tmux_last_dir" ]] && cd -q -- "$_tmux_last_dir"
      unset _tmux_last_dir
      # Name the session after the folder (dotfiles, then dotfiles-2, dotfiles-3 …) instead of
      # tmux's bare numbers, so prefix s reads like a list of projects. Your home folder is
      # "home". tmux turns . and : in a name into _, so this does too, before checking which
      # names are taken (one list-sessions call, not one check per name).
      _tmux_base=${${PWD:t}//[.:]/_}                      # the folder's name, tmux-safe
      [[ "$PWD" == "$HOME" ]] && _tmux_base=home
      _tmux_taken=$'\n'"$(tmux list-sessions -F '#{session_name}' 2>/dev/null)"$'\n'  # names in use, one per line
      _tmux_name=$_tmux_base; _tmux_n=2
      while [[ "$_tmux_taken" == *$'\n'"$_tmux_name"$'\n'* ]]; do  # taken: try the next number
        _tmux_name=$_tmux_base-$_tmux_n; (( _tmux_n++ ))
      done
      unset _tmux_base _tmux_taken _tmux_n  # tidy up (exec replaces the shell anyway)
      exec tmux new-session -s "$_tmux_name" -c "$PWD"   # a fresh, named session, in that folder, in this shell's place
      ;;
    attach)
      exec tmux new-session -A -s main  # join the session named main (made the first time), in this shell's place
      ;;
  esac                             # off, or anything else: no tmux
fi
