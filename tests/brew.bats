#!/usr/bin/env bats
# Tests for tasks/brew/install, tasks/brew/audit and tasks/capture. brew and code are the fakes in
# tests/stubs; each test hands them the output the real ones would print.

setup() {
  load helpers
  setup_home
  DOT="$BATS_TEST_TMPDIR/dot"; mkdir -p "$DOT/vscode"; touch "$DOT/manifest"
  printf 'brew "jq"\n' > "$DOT/Brewfile"
  printf '# a header\nms-python.python\n' > "$DOT/vscode/extensions.txt"
  OUT="$BATS_TEST_TMPDIR/out"; mkdir -p "$OUT" # the fake brew and code outputs each test writes
  export STUB_BREW_ENV="$OUT/brew-env"           # each brew call, with its HOMEBREW_NO_AUTO_UPDATE
  unset HOMEBREW_NO_AUTO_UPDATE                  # so only the task under test can set it
}

# every_brew_call_skips_update: brew was called, and every call had HOMEBREW_NO_AUTO_UPDATE=1.
# A check that only reads shouldn't make brew fetch its updates first: that's slow, and in a
# sandbox brew can't take its download lock, so the check fails.
every_brew_call_skips_update() {
  [ -s "$STUB_BREW_ENV" ]
  [ -z "$(grep -v ' NO_AUTO_UPDATE=1$' "$STUB_BREW_ENV")" ]
}

@test "brew:audit: tells brew not to update itself first" {
  DOTFILES="$DOT" run_task brew:audit
  every_brew_call_skips_update
}

@test "brew:install --dry-run: tells brew not to update itself first" {
  DOTFILES="$DOT" run_task brew:install --dry-run
  every_brew_call_skips_update
}

@test "capture: tells brew not to update itself before the dump" {
  printf 'brew "jq"\n' > "$OUT/dump"
  STUB_BREW_DUMP="$OUT/dump" DOTFILES="$DOT" run_task capture --dry-run
  every_brew_call_skips_update
}

@test "brew:audit: names a formula the stub says is installed but the Brewfile lacks" {
  printf '%s\n' 'Would uninstall casks:' 'zed' 'Would uninstall formulae:' 'tree' \
    'Would `brew cleanup`:' 'Would remove: /opt/homebrew/old (1 files, 1KB)' \
    'Run `brew bundle cleanup --force` to make these changes.' > "$OUT/cleanup"
  STUB_BREW_CLEANUP="$OUT/cleanup" STUB_EXIT=1 DOTFILES="$DOT" run_task brew:audit
  [ "$status" -eq 1 ]
  [[ "$output" == *"NOT IN BREWFILE tree"* ]]; [[ "$output" == *"NOT IN BREWFILE zed"* ]]
  [[ "$output" != *"/opt/homebrew/old"* ]] # brew's own cache cleanup is not Brewfile drift
}

@test "brew:audit: names a Brewfile entry that isn't installed" {
  printf '%s\n' "brew bundle can't satisfy your Brewfile's dependencies." \
    '→ Formula hello needs to be installed.' 'Satisfy missing dependencies with `brew bundle install`.' > "$OUT/check"
  STUB_BREW_CHECK="$OUT/check" DOTFILES="$DOT" run_task brew:audit
  [ "$status" -eq 1 ]; [[ "$output" == *"NOT INSTALLED hello"* ]]
}

@test "brew:audit: an outdated program is not counted as missing" {
  DOTFILES="$DOT" run_task brew:audit
  grep -q -- "bundle check --verbose --no-upgrade --file $DOT/Brewfile" "$STUB_LOG"
}

@test "brew:audit: VS Code extensions are left to the vscode check" {
  printf '%s\n' 'Would uninstall VSCode extensions:' 'ms-python.python' > "$OUT/cleanup"
  STUB_BREW_CLEANUP="$OUT/cleanup" DOTFILES="$DOT" run_task brew:audit
  [ "$status" -eq 0 ]; [[ "$output" != *ms-python* ]]
  grep -q -- "bundle cleanup --file $DOT/Brewfile --formulae --casks --taps" "$STUB_LOG"
}

@test "brew:audit: prints nothing, removes nothing and exits 0 when the Brewfile matches" {
  DOTFILES="$DOT" run_task brew:audit
  [ "$status" -eq 0 ]; [ -z "$output" ]
  [ -z "$(grep -- '--force' "$STUB_LOG")" ]
}

@test "brew:audit: a Brewfile brew can't read exits 2 and shows brew's error" {
  printf 'Error: Invalid Brewfile: unknown method frew\n' > "$OUT/check"
  STUB_BREW_CHECK="$OUT/check" STUB_EXIT=1 DOTFILES="$DOT" run_task brew:audit
  [ "$status" -eq 2 ]; [[ "$output" == *"Invalid Brewfile"* ]]
}

@test "brew:install: runs brew bundle on the repo's Brewfile" {
  DOTFILES="$DOT" run_task brew:install
  [ "$status" -eq 0 ]; grep -qx "brew bundle --file $DOT/Brewfile" "$STUB_LOG"
}

@test "brew:install --dry-run: lists what's missing, installs nothing and exits 0" {
  printf '%s\n' '→ Formula hello needs to be installed.' '→ Cask zed needs to be installed.' > "$OUT/check"
  STUB_BREW_CHECK="$OUT/check" STUB_EXIT=1 DOTFILES="$DOT" run_task brew:install --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"INSTALL hello"* ]]; [[ "$output" == *"INSTALL zed"* ]]
  [ -z "$(grep -x "brew bundle --file .*" "$STUB_LOG")" ]
}

@test "capture: rewrites the Brewfile and extensions.txt from what's installed" {
  printf '# a description\nbrew "jq"\nbrew "tree"\n' > "$OUT/dump"
  printf 'ms-python.python\nPrisma.prisma\n' > "$OUT/code"
  STUB_BREW_DUMP="$OUT/dump" STUB_CODE_EXTENSIONS="$OUT/code" DOTFILES="$DOT" run_task capture
  [ "$status" -eq 0 ]
  [[ "$(head -1 "$DOT/Brewfile")" == "# Brewfile:"* ]]; grep -qx 'brew "tree"' "$DOT/Brewfile"
  [[ "$(head -1 "$DOT/vscode/extensions.txt")" == "# vscode/extensions.txt:"* ]]
  grep -qx 'Prisma.prisma' "$DOT/vscode/extensions.txt"
  [[ "$output" == *"WRITE   Brewfile"* ]]; [[ "$output" == *"WRITE   vscode/extensions.txt"* ]]
}

@test "capture: gives each tap line a comment, since brew writes none" {
  printf 'tap "oven-sh/bun"\n# a description\nbrew "jq"\n' > "$OUT/dump"
  STUB_BREW_DUMP="$OUT/dump" DOTFILES="$DOT" run_task capture
  [ "$status" -eq 0 ]
  [[ "$(sed -n 4p "$DOT/Brewfile")" == "# "* ]] # after the 3-line header: the tap's comment,
  [ "$(sed -n 5p "$DOT/Brewfile")" = 'tap "oven-sh/bun"' ] # then the tap
}

@test "capture --dry-run: changes nothing" {
  printf 'brew "tree"\n' > "$OUT/dump"
  printf 'prisma.prisma\n' > "$OUT/code"
  STUB_BREW_DUMP="$OUT/dump" STUB_CODE_EXTENSIONS="$OUT/code" DOTFILES="$DOT" run_task capture --dry-run
  [ "$status" -eq 0 ]; [[ "$output" == *"WRITE   Brewfile"* ]]
  [ "$(cat "$DOT/Brewfile")" = 'brew "jq"' ]; grep -qx 'ms-python.python' "$DOT/vscode/extensions.txt"
}

@test "capture: a failed brew dump leaves the Brewfile alone" {
  STUB_EXIT=1 DOTFILES="$DOT" run_task capture
  [ "$status" -eq 1 ]; [ "$(cat "$DOT/Brewfile")" = 'brew "jq"' ]
}
