#!/usr/bin/env bats
# Tests for the tmux 🔴 flags: the Claude hooks in config/claude/hooks/ that put a 🔴 on the window
# of a Claude that's waiting, and the tmux scripts in config/tmux/ that clear it and list the
# flagged sessions in the status bar. The first tests use the fake tmux; the rest start a real
# tmux as a private server whose socket is a file in the test's own folder, never yours.

setup() {
  load helpers
  setup_home
  HOOKS="$DOTFILES_SRC/config/claude/hooks"
  TMUXDIR="$DOTFILES_SRC/config/tmux"
  SOCK="$BATS_TEST_TMPDIR/tmux.sock" # the private server, for the tests that start one
}

teardown() {
  # Stop this test's private server, and only that one: -S names its socket file.
  [ -n "${T:-}" ] && [ -S "$SOCK" ] && "$T" -S "$SOCK" kill-server 2>/dev/null
  true
}

# in_tmux: look as if we're in a tmux pane, for the fake tmux.
in_tmux() { export TMUX="/tmp/fake-tmux,1,0" TMUX_PANE="%1"; }

# link_scripts: put the scripts where tmux.conf and settings.json call them, in the test HOME.
link_scripts() {
  mkdir -p "$HOME/.config/tmux" "$HOME/.config/claude/hooks"
  for f in "$TMUXDIR"/*.sh; do ln -s "$f" "$HOME/.config/tmux/"; done
  for f in "$HOOKS"/*.sh; do ln -s "$f" "$HOME/.config/claude/hooks/"; done
}

# real_tmux: the real tmux, not the fake in tests/stubs.
real_tmux() { type -ap tmux | grep -v "^$DOTFILES_SRC/tests/stubs/" | head -1; }

# start_tmux: start a private tmux server with session s (window 1 runs sleep), and make it the
# server the scripts talk to: the real tmux first on PATH, and TMUX naming its socket, as inside
# a pane of it. Skips where a server can't start (Claude's sandbox).
start_tmux() {
  T="$(real_tmux)"; [ -n "$T" ] || skip "no tmux installed"
  mkdir -p "$BATS_TEST_TMPDIR/bin"; ln -sf "$T" "$BATS_TEST_TMPDIR/bin/tmux"
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
  echo 'set -g base-index 1' > "$BATS_TEST_TMPDIR/min.conf" # windows numbered from 1, as in yours
  run "$T" -S "$SOCK" -f "$BATS_TEST_TMPDIR/min.conf" new-session -d -s s 'sleep 60'
  [[ "$output" != *"Operation not permitted"* ]] ||
    skip "can't start a tmux server here (Claude's sandbox): run \`mise run test\` in your own pane"
  [ "$status" -eq 0 ]
  export TMUX="$SOCK,0,0"
  TMUX_PANE="$("$T" -S "$SOCK" display -p -t s:1 '#{pane_id}')"; export TMUX_PANE
  N="$(name s:1)" # window 1's name before any flag (with no client attached, tmux keeps it)
}

name() { "$T" -S "$SOCK" display -p -t "$1" '#{window_name}'; }      # a window's name
auto() { "$T" -S "$SOCK" display -p -t "$1" '#{automatic-rename}'; } # 1 if tmux names the window itself

# wait_for <seconds> <command…>: true as soon as the command succeeds, false if it never does.
wait_for() {
  local n=$(($1 * 10)); shift
  while [ "$n" -gt 0 ]; do "$@" && return 0; sleep 0.1; n=$((n - 1)); done
  return 1
}

# --- With the fake tmux

@test "flag: adds 🔴 to the window name inside tmux" {
  in_tmux
  STUB_TMUX_DISPLAY=work run "$HOOKS/tmux-flag-attention.sh"
  [ "$status" -eq 0 ]
  grep -qxF 'tmux rename-window -t work 🔴work' "$STUB_LOG"
}

@test "flag: does nothing outside tmux" {
  run "$HOOKS/tmux-flag-attention.sh"
  [ "$status" -eq 0 ]
  [ ! -s "$STUB_LOG" ] # tmux never called
}

@test "clear: removes the 🔴" {
  in_tmux
  STUB_TMUX_DISPLAY='🔴work' run "$TMUXDIR/tmux-clear-flag.sh" s:1
  [ "$status" -eq 0 ]
  grep -qxF 'tmux rename-window -t s:1 work' "$STUB_LOG"
}

@test "the Stop and clear hooks do nothing outside tmux either" {
  run "$HOOKS/tmux-flag-on-stop.sh"; [ "$status" -eq 0 ]
  run "$HOOKS/tmux-clear-attention.sh"; [ "$status" -eq 0 ]
  [ ! -s "$STUB_LOG" ]
}

@test "the hook and tmux scripts can be run (Claude and tmux call them by path)" {
  for f in "$HOOKS"/tmux-flag-attention.sh "$HOOKS"/tmux-flag-on-stop.sh "$HOOKS"/tmux-clear-attention.sh \
    "$TMUXDIR"/tmux-attention-summary.sh "$TMUXDIR"/tmux-clear-flag.sh; do
    [ -x "$f" ] || { echo "not executable: $f"; false; }
  done
}

# --- With a real tmux

@test "flag then clear: the window gets its name back, and tmux names it again" {
  start_tmux; link_scripts
  [ "$(auto s:1)" = 1 ]
  "$HOOKS/tmux-flag-attention.sh"
  [ "$(name s:1)" = "🔴$N" ]
  "$HOOKS/tmux-flag-attention.sh"                     # a second notification adds no second 🔴
  [ "$(name s:1)" = "🔴$N" ]
  "$HOOKS/tmux-clear-attention.sh"                     # what a prompt or a tool call runs
  [ "$(auto s:1)" = 1 ]                                # tmux names the window itself again…
  wait_for 2 eval '[ "$(name s:1)" = sleep ]'          # …after the program running in it, no 🔴
}

@test "flag: a window you named yourself keeps its name, without tmux renaming it" {
  start_tmux; link_scripts
  "$T" -S "$SOCK" rename-window -t s:1 mine           # turns automatic-rename off, as prefix , does
  "$HOOKS/tmux-flag-attention.sh"; [ "$(name s:1)" = '🔴mine' ]
  "$TMUXDIR/tmux-clear-flag.sh" s:1; [ "$(name s:1)" = mine ]
  [ "$(auto s:1)" = 0 ]
}

@test "flag on stop: flags the window after 3 seconds when no one is looking at it" {
  start_tmux; link_scripts
  run "$HOOKS/tmux-flag-on-stop.sh" 3>&-              # returns at once; the wait is in the background
  [ "$status" -eq 0 ]
  [ "$(name s:1)" = "$N" ]
  wait_for 6 eval '[ "$(name s:1)" = "🔴$N" ]'
}

@test "flag on stop: a prompt sent within the 3 seconds cancels it" {
  start_tmux; link_scripts
  "$HOOKS/tmux-flag-on-stop.sh" 3>&-                   # (3>&-: bats waits on anything holding fd 3)
  "$HOOKS/tmux-clear-attention.sh"                     # you answered Claude straight away
  sleep 4
  [ "$(name s:1)" = "$N" ]
}

@test "summary: names each session with a flagged window, and prints nothing when there's none" {
  start_tmux; link_scripts
  run "$TMUXDIR/tmux-attention-summary.sh"; [ "$status" -eq 0 ]; [ -z "$output" ]
  "$T" -S "$SOCK" new-session -d -s other 'sleep 60'
  "$T" -S "$SOCK" new-window -d -t other: 'sleep 60'
  "$HOOKS/tmux-flag-attention.sh"                      # s:1
  TMUX_PANE="$("$T" -S "$SOCK" display -p -t other:2 '#{pane_id}')" "$HOOKS/tmux-flag-attention.sh"
  run "$TMUXDIR/tmux-attention-summary.sh"
  [ "$output" = '🔴other,s  ' ] # each session once, then the two spaces the bar shows before the time
}

# load_conf: load the repo's tmux.conf into the private server. tpm is a fake that does nothing.
load_conf() {
  mkdir -p "$HOME/.config/tmux/plugins/tpm/bin"
  printf '#!/bin/sh\nexit 0\n' > "$HOME/.config/tmux/plugins/tpm/tpm"
  cp "$HOME/.config/tmux/plugins/tpm/tpm" "$HOME/.config/tmux/plugins/tpm/bin/install_plugins"
  chmod +x "$HOME/.config/tmux/plugins/tpm/tpm" "$HOME/.config/tmux/plugins/tpm/bin/install_plugins"
  run "$T" -S "$SOCK" source-file "$TMUXDIR/tmux.conf"
  [ "$status" -eq 0 ]; [ -z "$output" ]
}

@test "tmux.conf: selecting a flagged window clears its 🔴" {
  start_tmux; link_scripts; load_conf
  "$T" -S "$SOCK" new-window -d -t s:2 'sleep 60'
  TMUX_PANE="$("$T" -S "$SOCK" display -p -t s:2 '#{pane_id}')" "$HOOKS/tmux-flag-attention.sh"
  [[ "$(name s:2)" == 🔴* ]]
  "$T" -S "$SOCK" select-window -t s:2
  wait_for 3 eval '[[ "$(name s:2)" != 🔴* ]]'          # tmux names it again (sleep), without the 🔴
}

@test "tmux.conf: the status bar shows the 🔴 summary before the time, every 5 seconds" {
  start_tmux; link_scripts; load_conf
  [[ "$("$T" -S "$SOCK" show -gv status-right)" == *'#(~/.config/tmux/tmux-attention-summary.sh)%H:%M'* ]]
  [ "$("$T" -S "$SOCK" show -gv status-interval)" = 5 ]
}


# --- The Claude side

@test "claude/settings.json runs the hooks on the right events" {
  s="$(sed '/^[[:space:]]*\/\//d' "$DOTFILES_SRC/claude/settings.json")"
  cmd() { printf '%s' "$s" | jq -r --arg e "$1" '[.hooks[$e][]? | .hooks[].command] | join(" ")'; }
  [ "$(cmd Notification)" = '~/.config/claude/hooks/tmux-flag-attention.sh' ]
  [ "$(printf '%s' "$s" | jq -r '.hooks.Notification[0].matcher')" = 'permission_prompt|agent_needs_input' ]
  [ "$(cmd Stop)" = '~/.config/claude/hooks/tmux-flag-on-stop.sh' ]
  [ "$(cmd UserPromptSubmit)" = '~/.config/claude/hooks/tmux-clear-attention.sh' ]
  [ "$(cmd PreToolUse)" = '~/.config/claude/hooks/tmux-clear-attention.sh' ]
}

@test "manifest links the hooks folder into ~/.config/claude/hooks" {
  grep -qxF "$(printf 'each\tconfig/claude/hooks\t.config/claude/hooks')" <(sed 's/[[:space:]]*#.*//' "$DOTFILES_SRC/manifest")
}
