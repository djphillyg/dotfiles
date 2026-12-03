#!/usr/bin/env bats
# Tests for config/yazi: the real yazi runs in a private tmux server (its socket is a file in the
# test's own folder, -S), reading the repo's config, with fakes for micro and code. Keys are sent
# with tmux send-keys, and the fakes log what yazi asked them to open.

setup() {
  load helpers
  setup_home
  command -v yazi >/dev/null || skip "no yazi installed"
  T="$(type -ap tmux | grep -v "^$DOTFILES_SRC/tests/stubs/" | head -1)" # the real tmux, not the fake
  [ -n "$T" ] || skip "no tmux installed"
  SOCK="$BATS_TEST_TMPDIR/tmux.sock"                   # this test's private tmux server
  DIR="$BATS_TEST_TMPDIR/files"; mkdir -p "$DIR"       # the folder yazi opens in
  printf 'hello\n' > "$DIR/a.txt"                      # the first file, where yazi's cursor starts
  # A fake micro, first on PATH: it logs its arguments and exits, the way you'd quit micro.
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  printf '#!/bin/sh\nprintf "micro %%s\\n" "$*" >> "$STUB_LOG"\n' > "$BATS_TEST_TMPDIR/bin/micro"
  chmod +x "$BATS_TEST_TMPDIR/bin/micro"
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
  unset EDITOR VISUAL # so only the config can name micro
}

teardown() {
  # Stop this test's private server, and only that one: -S names its socket file.
  [ -n "${T:-}" ] && [ -S "$SOCK" ] && "$T" -S "$SOCK" kill-server 2>/dev/null
  true
}

# start_yazi: run yazi with the repo's config in a private tmux server, and wait until it shows
# the folder's files.
start_yazi() {
  run "$T" -S "$SOCK" -f /dev/null new-session -d -x 120 -y 30 -c "$DIR" \
    "YAZI_CONFIG_HOME='$DOTFILES_SRC/config/yazi' yazi"
  [[ "$output" != *"Operation not permitted"* ]] || skip "the sandbox blocks tmux's socket; run outside it"
  [ "$status" -eq 0 ]
  wait_for 'capture_screen | grep -q a.txt'
}

capture_screen() { "$T" -S "$SOCK" capture-pane -p; }

# wait_for <command>: run the command every 0.1 seconds until it succeeds; fail after 5 seconds.
wait_for() {
  local i
  for i in $(seq 50); do eval "$1" && return 0; sleep 0.1; done
  echo "never true: $1"; echo "--- screen:"; capture_screen; echo "--- log:"; cat "$STUB_LOG" 2>/dev/null
  return 1
}

@test "yazi: Enter opens a text file in micro" {
  start_yazi
  "$T" -S "$SOCK" send-keys Enter
  wait_for 'grep -q "^micro .*/a.txt$" "$STUB_LOG"'
}

@test "yazi: O opens the file in VS Code" {
  start_yazi
  "$T" -S "$SOCK" send-keys O
  wait_for 'grep -q "^code .*/a.txt$" "$STUB_LOG"'
}
