#!/usr/bin/env bats
# Tests for tasks/claude/settings, which writes ~/.claude/settings.json as a merge of the repo's
# claude/settings.json and the local claude-settings.json, and tasks/claude/install. Each test has
# its own fixture repo ($DOT), local folder ($LO) and empty HOME.

setup() {
  load helpers
  setup_home
  DOT="$BATS_TEST_TMPDIR/dot"; mkdir -p "$DOT/claude"; touch "$DOT/manifest"
  export LOCAL_OVERRIDES="$BATS_TEST_TMPDIR/local"; LO="$LOCAL_OVERRIDES"; mkdir -p "$LO"
  LIVE="$HOME/.claude/settings.json"
  LAST="$HOME/.claude/settings.last-merge.json"
}

shared() { printf '%s\n' "$1" > "$DOT/claude/settings.json"; } # the repo's file
local_() { printf '%s\n' "$1" > "$LO/claude-settings.json"; }  # the local file
settings() { DOTFILES="$DOT" run_task claude:settings "$@"; }
live() { jq -c "$1" "$LIVE"; }                                  # a value from the live file

@test "claude:settings: single values from the local file win" {
  shared '{"theme": "dark", "model": "opus", "env": {"A": "1", "B": "2"}}'
  local_ '{"theme": "light", "env": {"B": "3"}}'
  settings
  [ "$status" -eq 0 ]
  [ "$(live .theme)" = '"light"' ]; [ "$(live .model)" = '"opus"' ]
  [ "$(live .env)" = '{"A":"1","B":"3"}' ] # objects merge key by key
}

@test "claude:settings: deny lists from both files are joined without duplicates" {
  shared '{"permissions": {"deny": ["Read(~/.secrets.zsh)", "Bash(mise env *)"]}}'
  local_ '{"permissions": {"deny": ["Bash(mise env *)", "Read(**/client.key)"]}}'
  settings
  [ "$status" -eq 0 ]
  [ "$(live .permissions.deny)" = '["Read(~/.secrets.zsh)","Bash(mise env *)","Read(**/client.key)"]' ]
}

@test "claude:settings: hooks from both files are both kept" {
  shared '{"hooks": {"Stop": [{"hooks": [{"type": "command", "command": "shared-stop"}]}]}}'
  local_ '{"hooks": {"Stop": [{"hooks": [{"type": "command", "command": "local-stop"}]}],
                    "Notification": [{"hooks": [{"type": "command", "command": "local-note"}]}]}}'
  settings
  [ "$status" -eq 0 ]
  [ "$(live '[.hooks.Stop[].hooks[].command]')" = '["shared-stop","local-stop"]' ]
  [ "$(live '[.hooks.Notification[].hooks[].command]')" = '["local-note"]' ]
}

@test "claude:settings: stops and names the keys when the live file changed since the last merge" {
  shared '{"theme": "dark", "model": "opus"}'
  settings; [ "$status" -eq 0 ]
  jq '.theme = "light"' "$LIVE" > "$LIVE.new" && mv "$LIVE.new" "$LIVE" # Claude's /config, say
  settings
  [ "$status" -eq 1 ]
  [[ "$output" == *".theme"* ]]; [[ "$output" != *".model"* ]]
  [ "$(live .theme)" = '"light"' ]                                     # left alone
}

@test "claude:settings: a live change the inputs already agree with doesn't stop it" {
  shared '{"theme": "dark"}'
  settings
  jq '.theme = "light"' "$LIVE" > "$LIVE.new" && mv "$LIVE.new" "$LIVE"
  shared '{"theme": "light"}' # the change was copied into the repo's file
  settings
  [ "$status" -eq 0 ]
  cmp <(jq -S . "$LIVE") <(jq -S . "$LAST")
}

@test "claude:settings: the first run, with no last-merge copy, lists the differences and needs --force" {
  shared '{"theme": "dark", "model": "opus"}'
  mkdir -p "$HOME/.claude"; printf '{"theme": "light", "model": "opus", "voiceEnabled": true}\n' > "$LIVE"
  settings
  [ "$status" -eq 1 ]
  [[ "$output" == *".theme"* ]]; [[ "$output" == *".voiceEnabled"* ]]; [[ "$output" != *".model"* ]]
  [[ "$output" == *"--force"* ]]
  [ "$(live .theme)" = '"light"' ]; [ ! -e "$LAST" ]                   # nothing written
}

@test "claude:settings --force: backs up the live file, overwrites it and refreshes the last-merge copy" {
  shared '{"theme": "dark"}'
  mkdir -p "$HOME/.claude"; printf '{"theme": "light"}\n' > "$LIVE"
  settings --force
  [ "$status" -eq 0 ]
  [ "$(live .theme)" = '"dark"' ]
  cmp <(jq -S . "$LIVE") <(jq -S . "$LAST")
  backup="$(find "$HOME/.local/state/config-files/backups" -path '*/.claude/settings.json')"
  [ -n "$backup" ]; [ "$(jq -c .theme "$backup")" = '"light"' ]       # the old file, kept
}

@test "claude:settings --dry-run: works with no local file and changes nothing" {
  shared '{"theme": "dark"}'
  settings --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"WRITE"*"settings.json"* ]]
  [ ! -e "$LIVE" ]; [ ! -e "$LAST" ]; [ ! -e "$LO/claude-settings.json" ]
}

@test "claude:settings --dry-run: lists the keys a real run would change" {
  shared '{"theme": "dark", "attribution": {"commit": "", "pr": ""}}'
  mkdir -p "$HOME/.claude"; printf '{"theme": "dark"}\n' > "$LIVE"
  settings --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *".attribution"* ]]; [[ "$output" != *".theme"* ]]
  [ "$(live .)" = '{"theme":"dark"}' ]
}

@test "claude:settings: // comment lines in either file are left out" {
  printf '%s\n' '// the shared settings' '{' '  // the color theme' '  "theme": "dark"' '}' > "$DOT/claude/settings.json"
  printf '%s\n' '// this Mac' '{"model": "opus"}' > "$LO/claude-settings.json"
  settings
  [ "$status" -eq 0 ]
  [ "$(live .)" = '{"theme":"dark","model":"opus"}' ]
}

@test "claude:settings: the effort /effort saves per model doesn't count as a change" {
  shared '{"theme": "dark"}'
  settings
  jq '.modelSettings = {"some-model": {"effortLevel": "low"}}' "$LIVE" > "$LIVE.new" && mv "$LIVE.new" "$LIVE"
  settings
  [ "$status" -eq 0 ]
}

@test "claude:settings: names changed keys but never prints their values" {
  shared '{"env": {"JJ_EDITOR": "false"}}'
  settings
  jq '.env.SOME_TOKEN = "do-not-print-me"' "$LIVE" > "$LIVE.new" && mv "$LIVE.new" "$LIVE"
  settings
  [ "$status" -eq 1 ]
  [[ "$output" == *".env.SOME_TOKEN"* ]]; [[ "$output" != *"do-not-print-me"* ]]
}

@test "the repo's claude/settings.json turns attribution off and denies the key files" {
  s="$(sed '/^[[:space:]]*\/\//d' "$DOTFILES_SRC/claude/settings.json")"
  [ "$(printf '%s' "$s" | jq -c .attribution)" = '{"commit":"","pr":""}' ]
  [ "$(printf '%s' "$s" | jq -r .env.JJ_EDITOR)" = false ]
  # **/ covers the folder Claude runs in; //**/ covers every folder (a key file in another repo)
  for rule in 'Read(**/.env*)' 'Edit(**/.env*)' 'Read(**/mise.local.toml)' 'Read(**/mise.local.keys.json)' \
    'Read(//**/.env*)' 'Edit(//**/.env*)' 'Read(//**/mise.local.toml)' 'Edit(//**/mise.local.toml)' \
    'Read(//**/mise.local.keys.json)' 'Edit(//**/mise.local.keys.json)' \
    'Read(~/.config/mise/config.local.toml)' 'Read(~/.config/local-overrides/mise.toml)' \
    'Read(~/.config/local-overrides/mise.keys.json)' 'Read(~/.secrets.zsh)' 'Edit(~/.secrets.zsh)' \
    'Bash(mise env *)' 'Bash(mise set)' 'Bash(gh auth token *)'; do
    printf '%s' "$s" | jq -e --arg r "$rule" '.permissions.deny | index($r)' >/dev/null || { echo "missing: $rule"; false; }
  done
}

# --- claude:install

# no_claude_path: a PATH with no claude on it, and a fake curl that logs its arguments and prints
# an "installer" that says it ran.
no_claude_path() {
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  printf '#!/bin/sh\necho "curl $*" >> "$STUB_LOG"\necho "echo fake installer ran"\n' > "$BATS_TEST_TMPDIR/bin/curl"
  chmod +x "$BATS_TEST_TMPDIR/bin/curl"
  export PATH="$BATS_TEST_TMPDIR/bin:/usr/bin:/bin"
}

@test "claude:install: does nothing when claude is already installed" {
  run_task claude:install # the fake claude in tests/stubs is on PATH
  [ "$status" -eq 0 ]
  [[ "$output" == *"OK"*"claude"* ]]
  [ -z "$(grep '^curl' "$STUB_LOG" 2>/dev/null)" ]
}

@test "claude:install --dry-run: names the installer and runs nothing" {
  no_claude_path
  run_task claude:install --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"https://claude.ai/install.sh"* ]]
  [ ! -e "$STUB_LOG" ] || [ -z "$(grep '^curl' "$STUB_LOG")" ]
}

@test "claude:install: without claude, runs the native installer" {
  no_claude_path
  run_task claude:install
  [ "$status" -eq 0 ]
  grep -q '^curl -fsSL https://claude.ai/install.sh$' "$STUB_LOG"
  [[ "$output" == *"fake installer ran"* ]]
}
