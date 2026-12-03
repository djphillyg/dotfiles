#!/usr/bin/env bats
# Tests for zsh/zshrc and its topic files, run with the repo's zshrc linked into a throwaway HOME.

bats_require_minimum_version 1.5.0 # for `run --separate-stderr`

setup() {
  load helpers
  setup_home
}

# link_repo_zshrc: ~/.zshrc → the repo's zsh/zshrc, plus an empty local folder.
link_repo_zshrc() {
  ln -s "$DOTFILES_SRC/zsh/zshrc" "$HOME/.zshrc"
  mkdir -p "$HOME/.config/local-overrides"
}

@test "zshrc starts with nothing on stderr when oh-my-zsh and the local file are missing" {
  link_repo_zshrc; run --separate-stderr zsh -ic exit; [ -z "$stderr" ]
}

@test "zshrc sources the local file after the topic files" {
  link_repo_zshrc; echo 'print -r -- "seen=${+aliases[activate]}"' > "$HOME/.config/local-overrides/zshrc"
  run zsh -ic exit; [[ "$output" == *"seen=1"* ]]
}

@test "zshrc exports DOTFILES as the repo it's linked from" {
  link_repo_zshrc; run zsh -ic 'print -r -- "DOTFILES=$DOTFILES"'
  [[ "$output" == *"DOTFILES=$DOTFILES_SRC"* ]]
}

@test "zshrc puts ~/.local/bin on PATH" {
  link_repo_zshrc; run zsh -ic 'print -r -- "PATH=$PATH"'
  [[ "$output" == *"PATH=$HOME/.local/bin:"* || "$output" == *":$HOME/.local/bin:"* ]]
}

# fake_ssh: an ssh on PATH that prints the TERM the remote machine would be told.
fake_ssh() {
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  printf '#!/bin/sh\necho "remote TERM=$TERM"\n' > "$BATS_TEST_TMPDIR/bin/ssh"
  chmod +x "$BATS_TEST_TMPDIR/bin/ssh"
}

@test "in kitty, ssh tells the remote machine xterm-256color" {
  link_repo_zshrc; fake_ssh
  TERM=xterm-kitty PATH="$BATS_TEST_TMPDIR/bin:$PATH" run zsh -ic 'ssh box'
  [[ "$output" == *"remote TERM=xterm-256color"* ]]
}

@test "outside kitty, ssh passes TERM on unchanged" {
  link_repo_zshrc; fake_ssh
  TERM=tmux-256color PATH="$BATS_TEST_TMPDIR/bin:$PATH" run zsh -ic 'ssh box'
  [[ "$output" == *"remote TERM=tmux-256color"* ]]
}

@test "clear also wipes the scrollback (it prints CSI 3J)" {
  run zsh -fc "source $DOTFILES_SRC/zsh/30-aliases.zsh; eval clear"
  [[ "$output" == *$'\e[3J'* ]]
}

@test "REPOS is where the repos live" {
  run zsh -fc "source $DOTFILES_SRC/zsh/30-aliases.zsh; print -r -- \$REPOS"
  [ "$output" = "$HOME/repos" ]
}

@test "EDITOR and VISUAL are micro, so git and jj open micro for a message" {
  run zsh -fc "source $DOTFILES_SRC/zsh/30-aliases.zsh; print -r -- \$EDITOR \$VISUAL"
  [ "$output" = "micro micro" ]
}

@test "with fzf installed, Ctrl-R searches the history through fzf" {
  command -v fzf >/dev/null || skip "fzf isn't installed yet"
  need_pty # the bindings load only in a shell on a terminal
  run script -q /dev/null zsh -fic "source $DOTFILES_SRC/zsh/60-fzf.zsh; bindkey '^R'" </dev/null
  [[ "$output" == *fzf-history-widget* ]]
}

@test "without a terminal, 60-fzf.zsh loads quietly even with fzf installed" {
  run --separate-stderr zsh -fic "source $DOTFILES_SRC/zsh/60-fzf.zsh" </dev/null
  [ -z "$stderr" ]
}

@test "with zoxide installed, z jumps to a folder" {
  command -v zoxide >/dev/null || skip "zoxide isn't installed yet"
  run zsh -fic "source $DOTFILES_SRC/zsh/60-fzf.zsh; whence -w z"
  [ "$output" = "z: function" ]
}

@test "60-fzf.zsh says nothing when fzf and zoxide aren't installed" {
  run --separate-stderr env PATH=/usr/bin:/bin zsh -fic "source $DOTFILES_SRC/zsh/60-fzf.zsh"
  [ "$status" -eq 0 ]; [ -z "$stderr" ]
}

@test "zprofile sets up Homebrew's PATH" {
  grep -q 'brew shellenv' "$DOTFILES_SRC/zsh/zprofile"
}
