#!/usr/bin/env bats
# Tests for the global tasks `local:init` (makes ~/.config/local-overrides/) and `local` (checks it).

setup() {
  load helpers
  setup_home
  LO="$HOME/.config/local-overrides"
}

# line_for <file>: the output line `local` printed for <file>, e.g. "OK      gitconfig (…)".
line_for() { grep -E "^[A-Z]+ +$1([ :]|$)" <<<"$output" || true; }

# fake_dotfiles: a stand-in repo whose git config and zshrc load the local files, linked into HOME,
# so the "what reads it is in place" side of a check can be true. Sets DOT.
fake_dotfiles() {
  DOT="$BATS_TEST_TMPDIR/dot"
  mkdir -p "$DOT/config/git" "$DOT/zsh" "$HOME/.config/git"
  touch "$DOT/manifest"
  printf '[include]\n\tpath = %s/gitconfig\n' "$LO" > "$DOT/config/git/config"
  ln -s "$DOT/config/git/config" "$HOME/.config/git/config"
}

@test "local: on a fresh HOME every local file is MISSING, exit 1" {
  run_task local
  [ "$status" -eq 1 ]
  for f in zshrc gitconfig jj.toml ssh_config tmux.conf claude-settings.json CLAUDE.md mise.toml skills/; do
    [[ "$(line_for "$f")" == MISSING* ]]
  done
}

@test "local:init: copies each missing template and makes the mise and jj links" {
  run_task local/init
  [ -f "$HOME/.config/local-overrides/zshrc" ]
  [ "$(readlink "$HOME/.config/mise/config.local.toml")" = "$HOME/.config/local-overrides/mise.toml" ]
  [ "$(readlink "$HOME/.config/jj/conf.d/local.toml")" = "$HOME/.config/local-overrides/jj.toml" ]
}

@test "local:init: mise.toml is private (600) and so is the folder (700)" {
  run_task local/init
  [ "$(stat -f '%Lp' "$LO/mise.toml")" = 600 ]; [ "$(stat -f '%Lp' "$LO")" = 700 ]
}

@test "local:init: --dry-run prints the actions and changes nothing" {
  before=$(ls -laR "$HOME"); run_task local/init --dry-run
  [ "$status" -eq 0 ]; [[ "$output" == *SEED*zshrc* ]]; [ "$(ls -laR "$HOME")" = "$before" ]
}

@test "local:init: a fresh copy changes nothing: jj's user.email is the same before and after" {
  before="$(jj config get user.email 2>&1 || true)"
  run_task local/init
  after="$(jj config get user.email 2>&1 || true)"
  [ "$before" = "$after" ]
}

@test "local:init: the templates' only live lines are the two markers" { # A21
  for f in "$DOTFILES_SRC"/local-overrides.example/{zshrc,gitconfig,jj.toml,ssh_config,tmux.conf,mise.toml}; do
    live="$(grep -vE '^[[:space:]]*(#|$)' "$f" || true)"
    case "${f##*/}" in
      zshrc) [ "$live" = 'export LOCAL_OVERRIDES_ZSH=1' ] ;;
      tmux.conf) [ "$live" = 'set -g @local_overrides 1' ] ;;
      *) [ -z "$live" ] ;;
    esac
  done
}

@test "local:init: never overwrites an existing local file" {
  mkdir -p "$LO"; echo mine > "$LO/zshrc"
  run_task local/init
  [ "$(cat "$LO/zshrc")" = mine ]
}

@test "local:init: a second run prints only OK lines" {
  run_task local/init; run_task local/init
  [ "$status" -eq 0 ]; [ -z "$(grep -v '^OK ' <<<"$output")" ]
}

@test "local:init: links each local skill into ~/.claude/skills" {
  mkdir -p "$LO/skills/my-skill"; echo '# my skill' > "$LO/skills/my-skill/SKILL.md"
  run_task local/init
  [ "$(readlink "$HOME/.claude/skills/my-skill")" = "$LO/skills/my-skill" ]
}

@test "local: a file whose reader isn't in place yet is WARN 'not wired yet', exit 0" {
  run_task local/init; run_task local
  [ "$status" -eq 0 ]
  [[ "$(line_for zshrc)" == WARN*"zshrc: not wired yet"* ]]
  [[ "$(line_for mise.toml)" == OK* ]]; [[ "$(line_for skills/)" == OK* ]]
}

@test "local: jj.toml is OK when jj takes user.email from it" {
  run_task local/init
  printf '[user]\nemail = "you@client.example"\n' > "$LO/jj.toml"
  run_task local
  [[ "$(line_for jj.toml)" == OK* ]]
}

@test "local: jj.toml with no email yet is WARN" {
  run_task local/init; run_task local
  [[ "$(line_for jj.toml)" == WARN* ]]
}

@test "local: gitconfig is OK when user.email comes from the local file" {
  fake_dotfiles; mkdir -p "$LO"; printf '[user]\n\temail = you@client.example\n' > "$LO/gitconfig"
  DOTFILES="$DOT" run_task local
  [[ "$(line_for gitconfig)" == OK* ]]
}

@test "local: gitconfig is OFF when ~/.gitconfig also sets user.email (git reads it later, so it wins)" {
  fake_dotfiles; mkdir -p "$LO"; printf '[user]\n\temail = you@client.example\n' > "$LO/gitconfig"
  printf '[user]\n\temail = other@elsewhere.example\n' > "$HOME/.gitconfig"
  DOTFILES="$DOT" run_task local
  [ "$status" -eq 1 ]; [[ "$(line_for gitconfig)" == OFF* ]]
}

@test "local: zshrc is OK when a new shell sets the marker" {
  fake_dotfiles; mkdir -p "$LO"; echo 'export LOCAL_OVERRIDES_ZSH=1' > "$LO/zshrc"
  printf 'source %s/zshrc\n' "$LO" > "$DOT/zsh/zshrc"; ln -s "$DOT/zsh/zshrc" "$HOME/.zshrc"
  DOTFILES="$DOT" run_task local
  [[ "$(line_for zshrc)" == OK* ]]
}

@test "local: zshrc is OFF when ~/.zshrc doesn't load it, even if the outer shell has the marker" {
  fake_dotfiles; mkdir -p "$LO"; echo 'export LOCAL_OVERRIDES_ZSH=1' > "$LO/zshrc"
  echo '# loads nothing' > "$DOT/zsh/zshrc"; ln -s "$DOT/zsh/zshrc" "$HOME/.zshrc"
  LOCAL_OVERRIDES_ZSH=1 DOTFILES="$DOT" run_task local
  [[ "$(line_for zshrc)" == OFF* ]]
}

@test "local: ssh_config is OK when ssh resolves its first host" {
  mkdir -p "$LO" "$HOME/.ssh"; printf 'Host remote-box\n  HostName Remote-Box.example\n' > "$LO/ssh_config"
  printf 'Include %s/ssh_config\n' "$LO" > "$HOME/.ssh/config"
  run_task local
  [[ "$(line_for ssh_config)" == OK* ]]
}

@test "local: skills/ is OFF when a local skill isn't linked" {
  mkdir -p "$LO/skills/my-skill"
  run_task local
  [ "$status" -eq 1 ]; [[ "$(line_for skills/)" == OFF*my-skill* ]]
}

@test "local: claude-settings.json is OFF when it's newer than the last merge" {
  mkdir -p "$LO" "$HOME/.claude"; touch -t 202601010000 "$HOME/.claude/settings.last-merge.json"
  echo '{}' > "$LO/claude-settings.json"
  run_task local
  [[ "$(line_for claude-settings.json)" == OFF* ]]
}

# tmux_linked: ~/.config/tmux/tmux.conf links into the stand-in repo, and the local tmux.conf exists.
tmux_linked() {
  fake_dotfiles
  mkdir -p "$DOT/config/tmux" "$HOME/.config/tmux" "$LO"
  touch "$DOT/config/tmux/tmux.conf"
  ln -s "$DOT/config/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
  cp "$DOTFILES_SRC/local-overrides.example/tmux.conf" "$LO/tmux.conf"
}

@test "local: tmux.conf is WARN, not OFF, when the running tmux started before its config was linked" {
  tmux_linked
  linked_at="$(stat -f %m "$HOME/.config/tmux/tmux.conf")" # the link's own time (stat without -L)
  STUB_TMUX_DISPLAY="$((linked_at - 60))" DOTFILES="$DOT" run_task local # tmux's start_time
  [[ "$(line_for tmux.conf)" == "WARN    tmux.conf: not wired yet"*restart* ]]
}

@test "local: tmux.conf is OFF when tmux started after its config was linked and lacks the marker" {
  tmux_linked
  STUB_TMUX_DISPLAY="$(($(date +%s) + 60))" DOTFILES="$DOT" run_task local
  [[ "$(line_for tmux.conf)" == OFF* ]]
}

@test "local: WARN for a stray ~/.gitconfig-client" {
  touch "$HOME/.gitconfig-client"
  run_task local
  [[ "$output" == *WARN*".gitconfig-client"* ]]
}

@test "local: WARN for a stray file in ~/.oh-my-zsh/custom, not for the shipped examples" {
  mkdir -p "$HOME/.oh-my-zsh/custom/plugins/example" "$HOME/.oh-my-zsh/custom/themes"
  touch "$HOME/.oh-my-zsh/custom/example.zsh" "$HOME/.oh-my-zsh/custom/plugins/example/example.plugin.zsh"
  touch "$HOME/.oh-my-zsh/custom/themes/example.zsh-theme" "$HOME/.oh-my-zsh/custom/client.zsh"
  run_task local
  [[ "$output" == *WARN*"custom/client.zsh"* ]]; [[ "$output" != *WARN*"example"* ]]
}
