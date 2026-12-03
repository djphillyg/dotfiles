#!/usr/bin/env bats
# Tests for zsh/50-claude.zsh: plain `claude` resumes this folder's conversation. claude and tmux
# are the fakes in tests/stubs.

setup() {
  load helpers
  setup_home
}

# make_conversation: give this folder a saved conversation, where Claude Code keeps them:
# ~/.claude/projects/<the folder's full path, every character but A-Z a-z 0-9 turned into ->/.
make_conversation() {
  local dir
  dir="$(pwd -P | sed 's/[^A-Za-z0-9]/-/g')"
  mkdir -p "$HOME/.claude/projects/$dir"
  touch "$HOME/.claude/projects/$dir/x.jsonl"
}

# run_claude [args…]: run the claude function in a zsh that loads only 50-claude.zsh.
run_claude() {
  run zsh -fc 'source "$1"; shift; claude "$@"' zsh "$DOTFILES_SRC/zsh/50-claude.zsh" "$@"
}

@test "claude: resumes when this folder has a conversation" {
  make_conversation; run_claude; [ "$(cat "$STUB_LOG")" = "claude --continue" ]
}

@test "claude: starts fresh when this folder has none" {
  run_claude; [ "$(cat "$STUB_LOG")" = "claude" ]
}

@test "claude: a conversation in another folder doesn't count" {
  mkdir -p "$HOME/sub"; make_conversation; cd "$HOME/sub"
  run_claude; [ "$(cat "$STUB_LOG")" = "claude" ]
}

@test "claude --new: starts fresh" {
  make_conversation; run_claude --new; [ "$(cat "$STUB_LOG")" = "claude" ]
}

@test "claude --new: the other arguments pass through" {
  make_conversation; run_claude -p hello --new; [ "$(cat "$STUB_LOG")" = "claude -p hello" ]
}

@test "claude: other arguments pass through unchanged" {
  make_conversation; run_claude --resume abc; [ "$(cat "$STUB_LOG")" = "claude --resume abc" ]
}

@test "claude: Ctrl-C never starts a second Claude" { # Review Focus 4
  make_conversation; STUB_EXIT=130 run_claude; [ "$(wc -l < "$STUB_LOG")" -eq 1 ]
  [ "$status" -eq 130 ] # and the exit status comes back
}

@test "claude: in tmux, names the window claude:<folder> while automatic-rename is on" {
  TMUX=/tmp/x STUB_TMUX_DISPLAY=1 run_claude
  grep -qx "tmux rename-window -- claude:${HOME##*/}" "$STUB_LOG"
}

@test "claude: in tmux, leaves a window a layout named alone" {
  TMUX=/tmp/x STUB_TMUX_DISPLAY=0 run_claude
  [ -z "$(grep rename-window "$STUB_LOG")" ]
}

@test "cladue and laude run claude" {
  # eval: zsh -c parses its whole string before running it, so an alias it defines only applies
  # to text parsed later, as each line you type at a prompt is.
  run zsh -fc "source $DOTFILES_SRC/zsh/50-claude.zsh; eval cladue; eval laude"
  [ "$(grep -c '^claude$' "$STUB_LOG")" -eq 2 ]
}
