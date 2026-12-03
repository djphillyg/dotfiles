#!/usr/bin/env bats
# Tests for the global task `doctor`: its links, local, leaks, brew, vscode, mise and claude sections.

setup() {
  load helpers
  setup_home
  LO="$HOME/.config/local-overrides"
  mkdir -p "$LO"
  # A copy of the fixture repo, with what doctor reads from a repo: manifest, leak-allow, templates.
  cp -R "$DOTFILES_SRC/tests/fixtures/repo" "$BATS_TEST_TMPDIR/repo"
  FIX="$(cd "$BATS_TEST_TMPDIR/repo" && pwd -P)"
  cp "$DOTFILES_SRC/tests/fixtures/manifest" "$FIX/manifest"
  printf 'utilbox\nclaude-sso\nclaude-login\n' > "$FIX/leak-allow"
  cp -R "$DOTFILES_SRC/local-overrides.example" "$FIX/local-overrides.example"
  # A Brewfile and an extensions list that match what the fake brew and code report.
  printf 'brew "jq"\n' > "$FIX/Brewfile"
  mkdir -p "$FIX/vscode"; printf '# a header\nms-python.python\n' > "$FIX/vscode/extensions.txt"
  printf 'ms-python.python\n' > "$BATS_TEST_TMPDIR/code-extensions"
  export STUB_CODE_EXTENSIONS="$BATS_TEST_TMPDIR/code-extensions" # what the fake `code --list-extensions` prints
  mkdir -p "$FIX/claude"; printf '{"theme": "dark"}\n' > "$FIX/claude/settings.json" # the shared Claude settings
}

run_doctor() { DOTFILES="$FIX" run_task doctor "$@"; }

# fake_mise <file>: put a mise first on PATH whose `ls --missing` prints <file>, the way the real
# one lists a tool it hasn't installed; every other mise command goes to the real mise.
fake_mise() {
  local real
  real="$(command -v mise)"
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  printf '#!/bin/bash
if [ "$1 $2" = "ls --missing" ]; then cat %q; exit 0; fi
exec %q "$@"
' \
    "$1" "$real" > "$BATS_TEST_TMPDIR/bin/mise"
  chmod +x "$BATS_TEST_TMPDIR/bin/mise"
  export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
}
leak_lines() { grep '^LEAK ' <<<"$output" || true; }

@test "doctor: LEAK when a tracked file names a host from the local ssh_config" {
  printf 'Host clientbox\n  HostName clientbox.corp.example\n' > "$LO/ssh_config"
  echo 'ssh clientbox' >> "$FIX/zsh/zshrc"
  run_doctor
  [ "$status" -eq 1 ]; [[ "$(leak_lines)" == *"zsh/zshrc:2"*host* ]]
}

@test "doctor: a LEAK line never prints the needle itself" {
  printf 'Host clientbox\n  HostName clientbox.corp.example\n' > "$LO/ssh_config"
  echo 'ssh clientbox.corp.example' >> "$FIX/zsh/zshrc"
  run_doctor
  [ -n "$(leak_lines)" ]; [[ "$output" != *clientbox* ]]
}

@test "doctor: LEAK for an email, a 12-digit number, a zshrc function or alias, and a private word" {
  printf 'export WORK_EMAIL=pat@corp.example\nexport ACCOUNT=123456789012\n' > "$LO/zshrc"
  printf 'workhelper() { echo hi; }\nalias hopper="ssh x"\n' >> "$LO/zshrc"
  printf 'Pelican\n' > "$LO/private-words"
  printf 'pat@corp.example\n123456789012\nworkhelper\nhopper\nthe pelican project\n' > "$FIX/notes.md"
  run_doctor
  [ "$(leak_lines | grep -c 'notes.md')" -eq 5 ]
}

@test "doctor: a word in leak-allow is not a leak" {
  printf 'Host utilbox\n  HostName utilbox.corp.example\n' > "$LO/ssh_config"
  echo 'utilbox' >> "$FIX/zsh/zshrc"
  run_doctor
  [ -z "$(leak_lines)" ]; [[ "$output" == *"OK      leaks"* ]] # the check ran, and found nothing
}

@test "doctor: a placeholder copied from the templates is not a leak" {
  printf 'Host remote-box\n  HostName remote-box.example\n' > "$LO/ssh_config"
  echo 'ssh remote-box' >> "$FIX/zsh/zshrc"
  run_doctor
  [ -z "$(leak_lines)" ]; [[ "$output" == *"OK      leaks"* ]] # the check ran, and found nothing
}

@test "doctor: a needle shorter than 4 characters is skipped" {
  printf 'Host box\n' > "$LO/ssh_config"
  echo 'a box' >> "$FIX/zsh/zshrc"
  run_doctor
  [ -z "$(leak_lines)" ]; [[ "$output" == *"OK      leaks"* ]] # the check ran, and found nothing
}

@test "doctor: the local mise.toml is never read for needles" {
  printf '[env]\nOWNER = "pat@corp.example"\n' > "$LO/mise.toml"
  echo 'pat@corp.example' >> "$FIX/zsh/zshrc"
  run_doctor
  [ -z "$(leak_lines)" ]; [[ "$output" == *"OK      leaks"* ]] # the check ran, and found nothing
}

@test "doctor: links fails when a manifest link has become a real file" {
  DOTFILES="$FIX" run_task install
  rm "$HOME/.zshrc"; echo replaced > "$HOME/.zshrc"
  run_doctor
  [ "$status" -eq 1 ]; [[ "$output" == *"OFF     links"* ]]
}

@test "doctor: brew is OFF when brew:audit lists a difference" {
  printf '%s\n' '→ Formula hello needs to be installed.' > "$BATS_TEST_TMPDIR/check"
  STUB_BREW_CHECK="$BATS_TEST_TMPDIR/check" run_doctor
  [ "$status" -eq 1 ]
  [[ "$output" == *"NOT INSTALLED hello"* ]]; [[ "$output" == *"OFF     brew"* ]]
}

@test "doctor: vscode is OFF for an extension installed but not listed, or listed but not installed" {
  printf 'Prisma.prisma\n' > "$STUB_CODE_EXTENSIONS" # ms-python.python is listed, prisma.prisma installed
  run_doctor
  [ "$status" -eq 1 ]; [[ "$output" == *"OFF     vscode"* ]]
  [[ "$output" == *"NOT IN LIST Prisma.prisma"* ]]; [[ "$output" == *"NOT INSTALLED ms-python.python"* ]]
}

@test "doctor: vscode ignores case in extension IDs" {
  printf 'MS-Python.Python\n' > "$STUB_CODE_EXTENSIONS"
  run_doctor
  [[ "$output" == *"OK      vscode"* ]]
}

@test "doctor: mise is OFF when a global tool isn't installed" {
  printf 'node  26.8.2 (missing)  ~/.config/mise/config.toml  26.8.2\n' > "$BATS_TEST_TMPDIR/missing"
  fake_mise "$BATS_TEST_TMPDIR/missing"
  run_doctor
  [ "$status" -eq 1 ]
  [[ "$output" == *"NOT INSTALLED node@26.8.2"* ]]; [[ "$output" == *"OFF     mise"* ]]
}

# claude_merged: run claude:settings on the fixture, so the live file and its last-merge copy match.
claude_merged() { DOTFILES="$FIX" run_task claude:settings; [ "$status" -eq 0 ]; }

@test "doctor: claude is OK when the live settings are the current merge" {
  claude_merged
  run_doctor
  [[ "$output" == *"OK      claude ("* ]]
}

@test "doctor: claude is OFF, naming the key, when the live settings changed since the last merge" {
  claude_merged
  jq '.theme = "light"' "$HOME/.claude/settings.json" > "$BATS_TEST_TMPDIR/s" && mv "$BATS_TEST_TMPDIR/s" "$HOME/.claude/settings.json"
  run_doctor
  [ "$status" -eq 1 ]
  [[ "$output" == *"OFF     claude ("*".theme"* ]]
}

@test "doctor: claude is OFF when a settings file changed since the last merge" {
  claude_merged
  printf '{"theme": "dark", "model": "opus"}\n' > "$FIX/claude/settings.json"
  run_doctor
  [ "$status" -eq 1 ]
  [[ "$output" == *"OFF     claude ("*".model"* ]]
}

@test "doctor: claude is OFF before claude:settings has run" {
  run_doctor
  [[ "$output" == *"OFF     claude ("*"claude:settings"* ]]
}

@test "doctor: exit 0 when links, local, leaks, brew, vscode, mise and claude all pass" {
  printf 'source %s/zshrc\n' "$LO" > "$FIX/zsh/zshrc" # the fixture zshrc loads the local one
  DOTFILES="$FIX" run_task install; DOTFILES="$FIX" run_task local/init
  claude_merged
  run_doctor
  [ "$status" -eq 0 ]
  [[ "$output" == *"OK      links"* ]]; [[ "$output" == *"OK      local"* ]]; [[ "$output" == *"OK      leaks"* ]]
  [[ "$output" == *"OK      brew"* ]]; [[ "$output" == *"OK      vscode"* ]]; [[ "$output" == *"OK      mise ("* ]]
  [[ "$output" == *"OK      claude ("* ]]
}
