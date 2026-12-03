#!/usr/bin/env bats
# Tests for the repo's git, jj and ssh configs: the identity comes from the local folder, never the repo.

setup() {
  load helpers
  setup_home
  LO="$HOME/.config/local-overrides"
  mkdir -p "$LO" "$HOME/.config/git" "$HOME/.config/jj/conf.d"
}

@test "git: user.email comes from the local file through the include" {
  ln -s "$DOTFILES_SRC/config/git/config" "$HOME/.config/git/config"
  printf '[user]\n\temail = you@client.example\n' > "$LO/gitconfig"
  run git config --show-origin user.email
  [ "$output" = "file:$LO/gitconfig	you@client.example" ]
}

@test "jj: user.email comes from conf.d/local.toml" {
  ln -s "$DOTFILES_SRC/config/jj/config.toml" "$HOME/.config/jj/config.toml"
  printf '[user]\nemail = "you@client.example"\n' > "$LO/jj.toml"
  ln -s "$LO/jj.toml" "$HOME/.config/jj/conf.d/local.toml"
  run jj config get user.email
  [ "$output" = "you@client.example" ]
}

@test "the repo's git and jj configs hold no name or email" {
  ! grep -Eq '^[[:space:]]*(name|email)[[:space:]]*=' "$DOTFILES_SRC/config/git/config" "$DOTFILES_SRC/config/jj/config.toml"
}

@test "the repo's git config ends by including the local gitconfig" {
  [ "$(git config --file "$DOTFILES_SRC/config/git/config" --get-all include.path | tail -n 1)" = "~/.config/local-overrides/gitconfig" ]
}

@test "ssh/config's first line includes the local ssh_config" {
  [ "$(head -n 1 "$DOTFILES_SRC/ssh/config")" = "Include ~/.config/local-overrides/ssh_config" ]
}

@test "the repo's git config includes the local gitconfig last, so the local settings win" {
  last="$(grep -E '^\[' "$DOTFILES_SRC/config/git/config" | tail -1)"
  [ "$last" = "[include]" ]
  [ "$(grep -vE '^[[:space:]]*(#|$)' "$DOTFILES_SRC/config/git/config" | tail -1)" = $'\tpath = ~/.config/local-overrides/gitconfig' ]
}
