#!/usr/bin/env bats
# Tests for config/tmux/tmux-quit-when-alone.sh: when the last kitty window lets go of tmux, it
# ends tmux and every program the panes started, even ones that left the pane's process group
# (tmux kill-server's hang-up signal never reaches those). tmux is the fake in tests/stubs: it
# logs kill-server and reports the "pane" PIDs the test gives it, so no real tmux is touched.
# These tests list processes, which Claude's sandbox can't: run `mise run test` in your own pane.

setup() {
  load helpers
  setup_home
  SCRIPT="$DOTFILES_SRC/config/tmux/tmux-quit-when-alone.sh"
  export STUB_TMUX_PANES="$BATS_TEST_TMPDIR/panes"     # the fake's answer to list-panes
  export STUB_TMUX_CLIENTS="$BATS_TEST_TMPDIR/clients" # the fake's answer to list-clients
  : > "$STUB_TMUX_CLIENTS"                             # no kitty window attached, unless a test adds one
  ps -p $$ >/dev/null 2>&1 || skip "can't list processes here (Claude's sandbox): run \`mise run test\` in your own pane"
}

teardown() {
  # Stop the test's two programs, if a test left them running.
  [ -n "${PANE:-}" ] && kill "$PANE" 2>/dev/null
  [ -n "${CHILD:-}" ] && kill "$CHILD" 2>/dev/null
  true
}

# start_pane: start a "pane" (a sleep, PID in $PANE) with a child (another sleep, PID in $CHILD)
# that moved to its own process group, as programs Claude starts do. list-panes reports $PANE.
start_pane() {
  local pidfile="$BATS_TEST_TMPDIR/child.pid" i
  # The ( … ) subshell starts the pane and exits, so the pane isn't this test's own child: when
  # it ends, the system clears it away at once, instead of it lingering as a "zombie" that
  # kill -0 still finds. The child writes its PID to pidfile, leaves the process group, then
  # becomes `sleep 600`. 3>&-: close bats' own fd 3, or bats waits for these programs to end.
  ( bash -c 'perl -e "setpgrp(0,0); open(F, q(>), \$ARGV[0]); print F \$\$; close F; exec q(sleep), 600" "$1" & exec sleep 600' _ "$pidfile" >/dev/null 2>&1 3>&- &
    echo "$!" > "$STUB_TMUX_PANES" )
  PANE=$(cat "$STUB_TMUX_PANES")
  for i in 1 2 3 4 5 6 7 8 9 10; do # wait (up to 1s) for the child's PID
    [ -s "$pidfile" ] && break
    sleep 0.1
  done
  CHILD=$(cat "$pidfile")
  [ -n "$CHILD" ] && kill -0 "$CHILD" # the child is running
}

# gone PID: true if that process has ended. (A bare `! kill -0` line can't fail a bats test: bats
# ignores a `!` line's result unless it is the test's last line.)
gone() { if kill -0 "$1" 2>/dev/null; then return 1; fi; }
# not_logged TEXT: true if the fake tmux was never called with TEXT. (Same reason as gone.)
not_logged() { if grep -q -- "$1" "$STUB_LOG"; then return 1; fi; }

@test "quit-when-alone: no client left: tmux ends, and so does a child in its own process group" {
  start_pane
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  grep -qx "tmux kill-server" "$STUB_LOG" # tmux was told to end
  gone "$PANE"                            # the pane's program is gone
  gone "$CHILD"                           # and so is its child that left the process group
}

@test "quit-when-alone: a kitty window still attached: nothing ends" {
  start_pane
  echo "/dev/ttys001: home [80x24 xterm-kitty] (utf8)" > "$STUB_TMUX_CLIENTS"
  run "$SCRIPT"
  [ "$status" -eq 0 ]
  not_logged "kill-server"                # tmux keeps running
  kill -0 "$PANE"                         # the pane's program keeps running
  kill -0 "$CHILD"                        # and so does its child
}
