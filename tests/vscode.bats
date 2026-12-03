#!/usr/bin/env bats
# Tests for tasks/vscode/install, which installs the extensions in vscode/extensions.txt.

setup() {
  load helpers
  setup_home
  DOT="$BATS_TEST_TMPDIR/dot"; mkdir -p "$DOT/vscode"; touch "$DOT/manifest"
  printf '# a comment\nms-python.python\nEamodio.GitLens\nprisma.prisma\n' > "$DOT/vscode/extensions.txt"
  printf 'ms-python.python\neamodio.gitlens\n' > "$BATS_TEST_TMPDIR/installed"
  export STUB_CODE_EXTENSIONS="$BATS_TEST_TMPDIR/installed" # what the fake `code --list-extensions` prints
}

@test "vscode:install: installs only the missing extensions" {
  DOTFILES="$DOT" run_task vscode/install
  [ "$status" -eq 0 ]
  [ "$(grep -c -- '--install-extension' "$STUB_LOG")" -eq 1 ]; grep -q -- '--install-extension prisma.prisma' "$STUB_LOG"
  [[ "$output" == *"OK      ms-python.python"* ]]; [[ "$output" == *"INSTALL prisma.prisma"* ]]
}

@test "vscode:install --dry-run installs nothing" {
  DOTFILES="$DOT" run_task vscode/install --dry-run
  [ "$status" -eq 0 ]; [[ "$output" == *"INSTALL prisma.prisma"* ]]; ! grep -q -- '--install-extension' "$STUB_LOG"
}

@test "vscode:install: a failed install exits 1" {
  STUB_EXIT=1 DOTFILES="$DOT" run_task vscode/install
  [ "$status" -eq 1 ]
}
