#!/usr/bin/env bats
# Tests for the test harness itself: tests/helpers.bash and tests/stubs/.

setup() {
  load helpers # tests/helpers.bash: setup_home, run_task, need_pty
  setup_home   # an empty, throwaway HOME for every test
}

@test "setup_home gives each test an empty HOME away from the real one" {
  [ "$HOME" != "$REAL_HOME" ]
  [ -z "$(ls -A "$HOME")" ]
}

@test "run_task passes --flags as usage_ variables" {
  DOTFILES="$DOTFILES_SRC/tests/fixtures/harness" run_task show-usage --dry-run
  [ "$output" = "usage_dry_run=true" ]
}

@test "the stubs log their calls" {
  tmux new-session -s x; grep -q '^tmux new-session -s x$' "$STUB_LOG"
}
