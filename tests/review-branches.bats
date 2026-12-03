#!/usr/bin/env bats
# Tests for claude/skills/review-branches/scripts/review-branches.sh, which opens a review Claude
# per branch in a tmux window of your session. Each test has a throwaway origin repo and a clone of
# it, a fake gh that can't reach GitHub, and fake pgrep and lsof that report the new Claude running
# in the branch's worktree at once. The last test starts a real tmux as a private server.

setup() {
  load helpers
  setup_home
  SCRIPT="$DOTFILES_SRC/claude/skills/review-branches/scripts/review-branches.sh"
  SOCK="$BATS_TEST_TMPDIR/tmux.sock" # the private server, for the test that starts one
  ORIGIN="$BATS_TEST_TMPDIR/origin.git"; APP="$BATS_TEST_TMPDIR/app"
  git init -q --bare -b main "$ORIGIN"
  git clone -q "$ORIGIN" "$APP" 2>/dev/null
  git -C "$APP" config user.name Test; git -C "$APP" config user.email test@example.com
  printf '.claude/worktrees/\n' > "$APP/.gitignore"; mkdir -p "$APP/.claude/worktrees"
  git -C "$APP" add .gitignore; git -C "$APP" commit -qm init; git -C "$APP" push -q origin main
  git -C "$APP" remote set-head origin main # origin/HEAD, as a normal clone has it (the script reads it)
  # a branch on origin only, one commit past main: what someone asks Claude to review
  git -C "$APP" checkout -qb feature; echo x > "$APP/x"; git -C "$APP" add x; git -C "$APP" commit -qm feature
  git -C "$APP" push -q origin feature 2>/dev/null; git -C "$APP" checkout -q main; git -C "$APP" branch -qD feature
  # where the script puts the branch's worktree: beside the main checkout, as the script finds it
  WT="$(dirname "$(git -C "$APP" rev-parse --path-format=absolute --git-common-dir)")/.claude/worktrees/feature"

  mkdir -p "$BATS_TEST_TMPDIR/bin"
  printf '#!/bin/sh\nexit 1\n' > "$BATS_TEST_TMPDIR/bin/gh"                     # GitHub unreachable
  printf '#!/bin/sh\necho 4242\n' > "$BATS_TEST_TMPDIR/bin/pgrep"               # one claude running…
  printf '#!/bin/sh\necho p4242\necho "n%s"\n' "$WT" > "$BATS_TEST_TMPDIR/bin/lsof" # …in the worktree
  chmod +x "$BATS_TEST_TMPDIR"/bin/*
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
  cd "$APP" || return 1
}

teardown() {
  # Stop this test's private server, and only that one: -S names its socket file.
  [ -n "${T:-}" ] && [ -S "$SOCK" ] && "$T" -S "$SOCK" kill-server 2>/dev/null
  true
}

@test "review-branches: opens the review Claude in a tmux window of your session" {
  export TMUX="/tmp/fake-tmux,1,0" TMUX_PANE="%7"
  STUB_TMUX_DISPLAY=work run bash "$SCRIPT" feature  # the fake tmux says this pane's session is "work"
  [ "$status" -eq 0 ]
  grep -qxF "tmux display-message -p -t %7 #{session_name}" "$STUB_LOG"
  grep -qxF "tmux new-window -d -P -F #{pane_id} -t work: -n review:feature -c $WT" "$STUB_LOG"
  grep -q "^tmux send-keys -t %99 -l cd $WT && claude --name feature \"\$(cat " "$STUB_LOG" # typed into its shell
  grep -qxF "tmux send-keys -t %99 Enter" "$STUB_LOG"
  [[ "$output" == *"window opened"* ]]; [[ "$output" == *"running   $WT"* ]]
  [[ "$output" != *iTerm2* ]]
}

@test "review-branches: outside tmux, opens nothing and prints the command to run yourself" {
  run bash "$SCRIPT" feature
  [ "$status" -eq 0 ]
  [ -z "$(grep '^tmux' "$STUB_LOG" 2>/dev/null)" ]
  [[ "$output" == *"not inside tmux"* ]]
  [[ "$output" == *"cd $WT && claude --name feature"* ]] # the command, printed below the warning
}

@test "review-branches: in a real tmux, the window is review:<branch>, in the worktree, running claude" {
  T="$(type -ap tmux | grep -v "^$DOTFILES_SRC/tests/stubs/" | head -1)"; [ -n "$T" ] || skip "no tmux installed"
  ln -s "$T" "$BATS_TEST_TMPDIR/bin/tmux" # the real tmux, ahead of the fake
  # New windows run a bare bash (no startup files), so `claude` is the fake in tests/stubs.
  printf 'set -g base-index 1\nset -g default-command "/bin/bash --noprofile --norc"\n' > "$BATS_TEST_TMPDIR/min.conf"
  run "$T" -S "$SOCK" -f "$BATS_TEST_TMPDIR/min.conf" new-session -d -s work
  [[ "$output" != *"Operation not permitted"* ]] ||
    skip "can't start a tmux server here (Claude's sandbox): run \`mise run test\` in your own pane"
  export TMUX="$SOCK,0,0"
  TMUX_PANE="$("$T" -S "$SOCK" display -p -t work:1 '#{pane_id}')"; export TMUX_PANE
  run bash "$SCRIPT" feature
  [ "$status" -eq 0 ]
  [ "$("$T" -S "$SOCK" list-windows -t work -F '#{window_name} #{pane_current_path}' | tail -1)" = "review:feature $WT" ]
  [ "$("$T" -S "$SOCK" display -p -t work: '#{window_index}')" = 1 ] # you stay in your own window
  for _ in $(seq 30); do grep -q '^claude --name feature' "$STUB_LOG" 2>/dev/null && break; sleep 0.1; done
  grep -q '^claude --name feature' "$STUB_LOG"
}
