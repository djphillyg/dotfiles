#!/usr/bin/env bats
# Tests for tasks/install, the manifest engine, against a copy of tests/fixtures/repo.

setup() {
  load helpers
  setup_home
  cp -R "$DOTFILES_SRC/tests/fixtures/repo" "$BATS_TEST_TMPDIR/repo" # tests change this copy, never the fixture
  FIX="$(cd "$BATS_TEST_TMPDIR/repo" && pwd -P)"                      # resolved: $TMPDIR can sit behind a symlink
  MANIFEST="$BATS_TEST_TMPDIR/manifest"
  cp "$DOTFILES_SRC/tests/fixtures/manifest" "$MANIFEST"
}

run_install() { DOTFILES="$FIX" DOTFILES_MANIFEST="$MANIFEST" run_task install "$@"; }

@test "link: makes a symlink to the repo file" {
  run_install; [ "$status" -eq 0 ]
  [ "$(readlink "$HOME/.zshrc")" = "$FIX/zsh/zshrc" ]
}

@test "link: a destination path with spaces links whole" { # Review Focus 2
  run_install
  [ -L "$HOME/Library/Application Support/Code/User/settings.json" ]
}

@test "link: a real file in the way is SKIP, left alone, exit 1" {
  echo mine > "$HOME/.zshrc"; run_install
  [ "$status" -eq 1 ]; [[ "$output" == *SKIP*".zshrc"* ]]; [ "$(cat "$HOME/.zshrc")" = mine ]
}

@test "link --force: the real file moves to the dated backup folder, then links" {
  echo mine > "$HOME/.zshrc"; run_install --force
  [ -L "$HOME/.zshrc" ]; [ "$(cat "$HOME"/.local/state/config-files/backups/*/.zshrc)" = mine ]
}

@test "link: a link pointing somewhere else is repointed" {
  ln -s /tmp/elsewhere "$HOME/.zshrc"; run_install
  [ "$(readlink "$HOME/.zshrc")" = "$FIX/zsh/zshrc" ]
}

@test "link: a dangling link into the repo beside a link destination is pruned" {
  ln -s "$FIX/zsh/zshrc-old" "$HOME/.zshrc-old"; ln -s /tmp/not-ours "$HOME/.other"; run_install
  [ ! -L "$HOME/.zshrc-old" ]; [[ "$output" == *PRUNE*".zshrc-old"* ]]; [ -L "$HOME/.other" ]
}

@test "each: children are linked, the folder stays real, foreign entries stay" {
  mkdir -p "$HOME/.claude/skills/tool-installed"; run_install
  [ ! -L "$HOME/.claude/skills" ]; [ -L "$HOME/.claude/skills/a" ]; [ -d "$HOME/.claude/skills/tool-installed" ]
}

@test "each: a link to an entry deleted from the repo is pruned" {
  run_install; rm -r "$FIX/claude/skills/b"; run_install
  [ ! -e "$HOME/.claude/skills/b" ]; [[ "$output" == *PRUNE* ]]
}

@test "seed: copies once and never overwrites" {
  run_install; echo edited > "$HOME/.ssh/config"; run_install
  [ ! -L "$HOME/.ssh/config" ]; [ "$(cat "$HOME/.ssh/config")" = edited ]
}

@test "seed: a new ~/.ssh is made private (700)" {
  run_install
  [ "$(stat -f '%Lp' "$HOME/.ssh")" = 700 ]
}

@test "--dry-run: prints the actions and changes nothing" {
  before=$(ls -laR "$HOME"); run_install --dry-run
  [[ "$output" == *LINK* ]]; [ "$(ls -laR "$HOME")" = "$before" ]
}

@test "a second run prints only OK lines and changes nothing" { # Review Focus 1
  run_install; before=$(ls -laR "$HOME"); run_install
  [ "$status" -eq 0 ]; [ -z "$(grep -v '^OK ' <<<"$output")" ]; [ "$(ls -laR "$HOME")" = "$before" ]
}

@test "each: a child with no tracked files isn't linked" { # A7
  git -C "$FIX" init -q; git -C "$FIX" add -A; mkdir "$FIX/claude/skills/scratch"; touch "$FIX/claude/skills/scratch/x"
  run_install; [ ! -e "$HOME/.claude/skills/scratch" ]
}

@test "an unknown mode or a missing repo path exits 2 before changing anything" {
  printf 'copy\tzsh/zshrc\t.zshrc\n' >> "$MANIFEST"; run_install
  [ "$status" -eq 2 ]; [ ! -e "$HOME/.zshrc" ]
}

@test "a missing repo path exits 2 before changing anything" {
  printf 'link\tzsh/nope\t.nope\n' >> "$MANIFEST"; run_install
  [ "$status" -eq 2 ]; [ ! -e "$HOME/.zshrc" ]; [[ "$output" == *"zsh/nope"* ]]
}

@test "a link row whose repo path isn't tracked exits 2" { # A7
  git -C "$FIX" init -q; git -C "$FIX" add -A; echo x > "$FIX/zsh/untracked"
  printf 'link\tzsh/untracked\t.untracked\n' >> "$MANIFEST"; run_install
  [ "$status" -eq 2 ]; [ ! -e "$HOME/.zshrc" ]
}

@test "a comment after a row is ignored" {
  printf 'link\tzsh/zshrc\t.zshrc2 # a second link, with a comment\n' >> "$MANIFEST"; run_install
  [ "$status" -eq 0 ]; [ "$(readlink "$HOME/.zshrc2")" = "$FIX/zsh/zshrc" ]
}

@test "install works when started from a folder it can't write to (as doctor starts it, from ~)" {
  mkdir "$BATS_TEST_TMPDIR/locked"; chmod 555 "$BATS_TEST_TMPDIR/locked"; cd "$BATS_TEST_TMPDIR/locked"
  run_install --dry-run
  [ "$status" -eq 0 ]; [[ "$output" != *"temp file"* ]]
}
