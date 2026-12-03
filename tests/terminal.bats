#!/usr/bin/env bats
# Tests for zsh/40-terminal.zsh: when a new terminal window starts tmux by itself. The shell runs
# under `script`, so it has a terminal, as a new kitty window does; tmux is the fake in tests/stubs.

setup() {
  load helpers
  setup_home
}

# run_terminal_zsh: an interactive zsh with a terminal that only loads 40-terminal.zsh.
run_terminal_zsh() {
  # script's stdin is /dev/null (see need_pty); zsh inside still has a terminal on stdin and stdout.
  run script -q /dev/null zsh -fic "source $DOTFILES_SRC/zsh/40-terminal.zsh" </dev/null
  output="${output//$'\r'/}" # script ends each line with \r\n
}

@test "autostart: starts tmux in kitty" {
  need_pty
  KITTY_WINDOW_ID=1 run_terminal_zsh; grep -q new-session "$STUB_LOG"
}

@test "autostart: never in VS Code's terminal" { # Review Focus 3
  need_pty
  KITTY_WINDOW_ID=1 TERM_PROGRAM=vscode run_terminal_zsh; [ ! -s "$STUB_LOG" ]
}

@test "autostart: never inside tmux" {
  need_pty
  KITTY_WINDOW_ID=1 TMUX=/tmp/x run_terminal_zsh; [ ! -s "$STUB_LOG" ]
}

@test "autostart: never in Claude's shells" {
  need_pty
  KITTY_WINDOW_ID=1 CLAUDECODE=1 run_terminal_zsh; [ ! -s "$STUB_LOG" ]
}

@test "autostart: never without a terminal, as in a script's zsh -ic (the local check)" {
  KITTY_WINDOW_ID=1 run zsh -fic "source $DOTFILES_SRC/zsh/40-terminal.zsh" </dev/null
  [ ! -s "$STUB_LOG" ]
}

@test "autostart: still starts tmux in iTerm2, until it's retired" {
  need_pty
  TERM_PROGRAM=iTerm.app run_terminal_zsh; grep -q new-session "$STUB_LOG"
}

@test "autostart: new starts the session in the folder of the last-used tmux pane" {
  need_pty
  mkdir -p "$BATS_TEST_TMPDIR/proj"
  printf '100 /\n200 %s\n' "$BATS_TEST_TMPDIR/proj" > "$BATS_TEST_TMPDIR/clients" # activity time, folder
  STUB_TMUX_CLIENTS="$BATS_TEST_TMPDIR/clients" KITTY_WINDOW_ID=1 run_terminal_zsh
  grep -qx "tmux new-session -c $BATS_TEST_TMPDIR/proj" "$STUB_LOG"
}

@test "autostart: attach joins the one session named main" {
  need_pty
  TMUX_AUTOSTART=attach KITTY_WINDOW_ID=1 run_terminal_zsh
  grep -qx 'tmux new-session -A -s main' "$STUB_LOG"
}

@test "autostart: off never starts tmux" {
  need_pty
  TMUX_AUTOSTART=off KITTY_WINDOW_ID=1 run_terminal_zsh; [ ! -s "$STUB_LOG" ]
}
