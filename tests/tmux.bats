#!/usr/bin/env bats
# Tests for config/tmux/tmux.conf. The real tmux runs only as a private server whose socket is a
# file in the test's own folder (-S), never the tmux server you're working in.

setup() {
  load helpers
  setup_home
  CONF="$DOTFILES_SRC/config/tmux/tmux.conf"
  SOCK="$BATS_TEST_TMPDIR/tmux.sock" # this test's private server
}

teardown() {
  # Stop this test's private server, and only that one: -S names its socket file.
  [ -n "${T:-}" ] && [ -S "$SOCK" ] && "$T" -S "$SOCK" kill-server 2>/dev/null
  true
}

# real_tmux: the real tmux, not the fake in tests/stubs.
real_tmux() { type -ap tmux | grep -v "^$DOTFILES_SRC/tests/stubs/" | head -1; }

# load_conf [file]: start a private tmux server and load tmux.conf (or file) into it for real.
# tpm is a fake that does nothing, so nothing is cloned or installed.
load_conf() {
  T="$(real_tmux)"; [ -n "$T" ] || skip "no tmux installed"
  mkdir -p "$HOME/.config/tmux/plugins/tpm/bin"
  printf '#!/bin/sh\nexit 0\n' > "$HOME/.config/tmux/plugins/tpm/tpm"
  cp "$HOME/.config/tmux/plugins/tpm/tpm" "$HOME/.config/tmux/plugins/tpm/bin/install_plugins"
  chmod +x "$HOME/.config/tmux/plugins/tpm/tpm" "$HOME/.config/tmux/plugins/tpm/bin/install_plugins"
  run "$T" -S "$SOCK" -f /dev/null new-session -d -s t 'sleep 60' \; source-file "${1:-$CONF}"
  [[ "$output" != *"Operation not permitted"* ]] ||
    skip "can't start a tmux server here (Claude's sandbox): run \`mise run test\` in your own pane"
}

@test "tmux.conf loads into tmux with no errors" {
  load_conf
  [ "$status" -eq 0 ]; [ -z "$output" ]
}

@test "tmux.conf: a wrong option name is caught (the check above can fail)" {
  cp "$CONF" "$BATS_TEST_TMPDIR/bad.conf"; echo 'set -g no-such-option on' >> "$BATS_TEST_TMPDIR/bad.conf"
  load_conf "$BATS_TEST_TMPDIR/bad.conf"
  [ "$status" -ne 0 ]; [[ "$output" == *no-such-option* ]]
}

@test "tmux.conf: the side-by-side layout's main pane is 58% wide" {
  load_conf
  [ "$("$T" -S "$SOCK" show -gv main-pane-width)" = "58%" ]
}

@test "tmux.conf: prefix | and prefix - split, in the current folder" {
  load_conf
  "$T" -S "$SOCK" list-keys -T prefix > "$BATS_TEST_TMPDIR/keys"
  grep -qE '^bind-key +-T prefix \| +split-window -h -c "#\{pane_current_path\}"$' "$BATS_TEST_TMPDIR/keys"
  grep -qE '^bind-key +-T prefix - +split-window -v -c "#\{pane_current_path\}"$' "$BATS_TEST_TMPDIR/keys"
}

@test "tmux.conf: prefix ? shows KEYS.md in a popup" {
  load_conf
  "$T" -S "$SOCK" list-keys -T prefix > "$BATS_TEST_TMPDIR/keys"
  grep -qE '^bind-key +-T prefix \? +display-popup .*glow -p ~/repos/config-files/KEYS.md' "$BATS_TEST_TMPDIR/keys"
}

@test "tmux.conf: the local tmux.conf loads last, so its settings win" { # A23
  mkdir -p "$HOME/.config/local-overrides"
  printf 'set -g @local_overrides 1\nset -g main-pane-width 50%%\n' > "$HOME/.config/local-overrides/tmux.conf"
  load_conf
  [ "$("$T" -S "$SOCK" show -gv @local_overrides)" = 1 ]
  [ "$("$T" -S "$SOCK" show -gv main-pane-width)" = "50%" ]
}

@test "tmux.conf loads tpm and then the local file, as its last two lines" { # A23
  last2="$(grep -vE '^[[:space:]]*(#|$)' "$CONF" | tail -2)"
  [[ "$(head -1 <<<"$last2")" == "run '~/.config/tmux/plugins/tpm/tpm'"* ]]
  [[ "$(tail -1 <<<"$last2")" == "if-shell 'test -f ~/.config/local-overrides/tmux.conf' 'source-file ~/.config/local-overrides/tmux.conf'"* ]]
}
