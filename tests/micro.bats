#!/usr/bin/env bats
# Tests for config/micro: the real micro runs in a private tmux server (its socket is a file in
# the test's own folder, -S), on a copy of the repo's config folder, and keys are sent with tmux
# send-keys.

setup() {
  load helpers
  setup_home
  command -v micro >/dev/null || skip "no micro installed"
  T="$(type -ap tmux | grep -v "^$DOTFILES_SRC/tests/stubs/" | head -1)" # the real tmux, not the fake
  [ -n "$T" ] || skip "no tmux installed"
  SOCK="$BATS_TEST_TMPDIR/tmux.sock"            # this test's private tmux server
  CONF="$BATS_TEST_TMPDIR/micro"; mkdir -p "$CONF" # a copy of config/micro, so micro writes nothing in the repo
  cp "$DOTFILES_SRC"/config/micro/*.json "$CONF"/ 2>/dev/null || true
  printf 'hello\n' > "$BATS_TEST_TMPDIR/a.txt"
}

teardown() {
  # Stop this test's private server, and only that one: -S names its socket file.
  [ -n "${T:-}" ] && [ -S "$SOCK" ] && "$T" -S "$SOCK" kill-server 2>/dev/null
  true
}

# start_micro: open a.txt in micro with the copied config, and wait until it shows the file.
start_micro() {
  run "$T" -S "$SOCK" -f /dev/null new-session -d -x 100 -y 20 \
    "micro -config-dir '$CONF' '$BATS_TEST_TMPDIR/a.txt'"
  [[ "$output" != *"Operation not permitted"* ]] || skip "the sandbox blocks tmux's socket; run outside it"
  [ "$status" -eq 0 ]
  wait_for 'capture_screen | grep -q hello'
}

capture_screen() { "$T" -S "$SOCK" capture-pane -p; }

# wait_for <command>: run the command every 0.1 seconds until it succeeds; fail after 5 seconds.
wait_for() {
  local i
  for i in $(seq 50); do eval "$1" && return 0; sleep 0.1; done
  echo "never true: $1"; echo "--- screen:"; capture_screen
  return 1
}

@test "micro: reads settings.json, comments and all: the colorscheme is simple" {
  start_micro
  ! capture_screen | grep -qi error           # no "Error reading settings.json" or the like
  "$T" -S "$SOCK" send-keys C-e 'show colorscheme' Enter # micro's command bar: print the setting
  wait_for 'capture_screen | grep -qx "simple *"'
}

@test "micro: starting and quitting leaves its config files as they were" {
  [ -f "$CONF/settings.json" ]
  [ -f "$CONF/bindings.json" ]
  cp "$CONF/settings.json" "$BATS_TEST_TMPDIR/settings.before"
  cp "$CONF/bindings.json" "$BATS_TEST_TMPDIR/bindings.before"
  start_micro
  "$T" -S "$SOCK" send-keys C-q                  # quit micro; the session ends with it
  wait_for '! "$T" -S "$SOCK" has-session 2>/dev/null'
  cmp "$CONF/settings.json" "$BATS_TEST_TMPDIR/settings.before"
  cmp "$CONF/bindings.json" "$BATS_TEST_TMPDIR/bindings.before"
}
