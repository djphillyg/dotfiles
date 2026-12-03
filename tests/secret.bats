#!/usr/bin/env bats
# Tests for the global tasks secret:add, secret:ls and secret:rm (config/mise/tasks/secret/). Every
# value here is fake. PROJ is a throwaway git repo whose .git/info/exclude ignores both project
# files; LO is a throwaway local folder. Claude's sandbox can't read mise.local.* files, so there
# these tests skip; they run in full in your own pane.

VALUE='  a "quoted" back\slash $HOME {{ env.HOME }} # not a comment  '

setup() {
  load helpers
  setup_home
  export LOCAL_OVERRIDES="$BATS_TEST_TMPDIR/local"; LO="$LOCAL_OVERRIDES"; mkdir -p "$LO"
  PROJ="$BATS_TEST_TMPDIR/proj"; mkdir -p "$PROJ"; git -C "$PROJ" init -q -b main
  printf 'mise.local.toml\nmise.local.keys.json\n' >> "$PROJ/.git/info/exclude"
  PROJ="$(cd "$PROJ" && pwd -P)"
  # Can this process read a mise.local.* file? Claude's sandbox says no.
  mkdir -p "$BATS_TEST_TMPDIR/probe"; echo probe > "$BATS_TEST_TMPDIR/probe/mise.local.toml"
  cat "$BATS_TEST_TMPDIR/probe/mise.local.toml" >/dev/null 2>&1 ||
    skip "Claude's sandbox can't read key files: run \`mise run test\` in your own pane"
}

add() { local name="$1"; shift; cd "$PROJ" && run_task secret/add usage_name="$name" "$@"; } # add NAME [flags] <<<value
add_canary() { add DOTFILES_CANARY <<<"$VALUE"; }
env_of() { (cd "$1" && mise env --json 2>/dev/null | jq -r --arg n "$2" '.[$n] // empty'); } # what mise gives NAME in DIR
LINE='_.file = { path = "mise.local.keys.json", redact = true }'

@test "secret:add: spaces, quotes, backslash, \$, {{ }} and # come back exactly" {
  add_canary
  [ "$status" -eq 0 ]
  [ "$(env_of "$PROJ" DOTFILES_CANARY)" = "$VALUE" ]
}

@test "secret:add: the value never appears in its output" {
  add_canary
  [[ "$output" != *quoted* ]]
  [[ "$output" == *"ADDED"*"DOTFILES_CANARY -> $PROJ/mise.local.keys.json"* ]]
}

@test "secret:add: the keys file is mode 600" {
  add_canary
  [ "$(stat -f %Lp "$PROJ/mise.local.keys.json")" = 600 ]
}

@test "secret:add: mise commands work in the folder afterwards (the config is trusted)" {
  add_canary
  run bash -c 'cd "$1" && mise env --json >/dev/null' _ "$PROJ"
  [ "$status" -eq 0 ]; [[ "$output" != *trust* ]]
}

@test "secret:add: a new mise.local.toml has a comment, [env] and the _.file line" {
  add_canary
  [ "$(head -1 "$PROJ/mise.local.toml" | cut -c1)" = "#" ]
  grep -qxF '[env]' "$PROJ/mise.local.toml"
  grep -qF "$LINE" "$PROJ/mise.local.toml"
}

@test "secret:add: an existing mise.local.toml with its own [env] keeps its lines and gains the _.file line" {
  printf '# mine\n[tools]\n\n[env] # my variables\nFOO = "bar"\n' > "$PROJ/mise.local.toml"
  add_canary
  [ "$status" -eq 0 ]
  [ "$(sed -n 4p "$PROJ/mise.local.toml")" = '[env] # my variables' ]
  [[ "$(sed -n 5p "$PROJ/mise.local.toml")" == "$LINE"* ]]   # right after the header
  [ "$(grep -v '_\.file' "$PROJ/mise.local.toml")" = "$(printf '# mine\n[tools]\n\n[env] # my variables\nFOO = "bar"')" ]
  [ "$(env_of "$PROJ" FOO)" = bar ]; [ "$(env_of "$PROJ" DOTFILES_CANARY)" = "$VALUE" ]
}

@test "secret:add: a mise.local.toml without [env] gets one at the end" {
  printf '[tools]\n' > "$PROJ/mise.local.toml"
  add_canary
  [ "$status" -eq 0 ]
  [ "$(head -1 "$PROJ/mise.local.toml")" = '[tools]' ]
  [ "$(env_of "$PROJ" DOTFILES_CANARY)" = "$VALUE" ]
}

@test "secret:add: a config that loads a different file is left alone, with the line to add by hand" {
  printf '[env]\n_.file = ".env.json"\n' > "$PROJ/mise.local.toml"
  add_canary
  [ "$status" -eq 2 ]
  [[ "$output" == *"$LINE"* ]]
  [ "$(cat "$PROJ/mise.local.toml")" = "$(printf '[env]\n_.file = ".env.json"')" ]
  [ ! -e "$PROJ/mise.local.keys.json" ]
}

@test "secret:add: in a branch folder it writes the main checkout's files" {
  git -C "$PROJ" -c user.name=T -c user.email=t@example.com commit -q --allow-empty -m init
  BR="$PROJ/.claude/worktrees/b"; git -C "$PROJ" worktree add -q -b b "$BR"
  cd "$BR" && run_task secret/add usage_name=DOTFILES_CANARY <<<"$VALUE"
  [ "$status" -eq 0 ]
  [ -f "$PROJ/mise.local.keys.json" ]; [ -f "$PROJ/mise.local.toml" ]
  [ ! -e "$BR/mise.local.keys.json" ]; [ ! -e "$BR/mise.local.toml" ]
  [ "$(env_of "$BR" DOTFILES_CANARY)" = "$VALUE" ]           # the branch folder sees it too
}

@test "secret:add: outside a git repo it exits 2 and writes nothing" {
  mkdir "$BATS_TEST_TMPDIR/plain"; cd "$BATS_TEST_TMPDIR/plain"
  run_task secret/add usage_name=DOTFILES_CANARY <<<"$VALUE"
  [ "$status" -eq 2 ]
  [ -z "$(ls -A "$BATS_TEST_TMPDIR/plain")" ]; [ -z "$(ls -A "$LO")" ]
}

@test "secret:add: warns when git doesn't ignore the keys file" {
  : > "$PROJ/.git/info/exclude"
  add_canary
  [ "$status" -eq 0 ]
  [[ "$output" == *WARN*mise.local.keys.json* ]]
}

@test "secret:add: a name that isn't a variable name exits 2" {
  add 1BAD <<<"x-fake"; [ "$status" -eq 2 ]
  add A-B <<<"x-fake"; [ "$status" -eq 2 ]
  [ ! -e "$PROJ/mise.local.keys.json" ]
}

@test "secret:add: an empty value exits 2 and stores nothing" {
  add DOTFILES_CANARY <<<""
  [ "$status" -eq 2 ]
  [ ! -e "$PROJ/mise.local.keys.json" ]; [ ! -e "$PROJ/mise.local.toml" ]
}

@test "secret:add: adding a name again replaces its value" {
  add DOTFILES_CANARY <<<"first-fake"; add DOTFILES_CANARY <<<"second-fake"
  [ "$(env_of "$PROJ" DOTFILES_CANARY)" = second-fake ]
  [ "$(grep -c '_\.file' "$PROJ/mise.local.toml")" = 1 ]      # wired once
}

@test "secret:add --dry-run: names the files, asks for nothing and writes nothing" {
  add DOTFILES_CANARY --dry-run </dev/null
  [ "$status" -eq 0 ]
  [[ "$output" == *"$PROJ/mise.local.keys.json"* ]]; [[ "$output" == *"$LINE"* ]]
  [ ! -e "$PROJ/mise.local.keys.json" ]; [ ! -e "$PROJ/mise.local.toml" ]
}

@test "secret:ls: prints names only" {
  add_canary; add OTHER_KEY <<<"other-fake-value"
  cd "$PROJ" && run_task secret/ls
  [ "$status" -eq 0 ]
  [ "$output" = "$(printf 'DOTFILES_CANARY\nOTHER_KEY')" ]
}

@test "secret:rm: removes one name" {
  add_canary; add OTHER_KEY <<<"other-fake-value"
  cd "$PROJ" && run_task secret/rm usage_name=DOTFILES_CANARY
  [ "$status" -eq 0 ]; [[ "$output" == *"REMOVED"*"DOTFILES_CANARY"* ]]
  [ "$(jq -r 'keys[]' "$PROJ/mise.local.keys.json")" = OTHER_KEY ]
  grep -qF "$LINE" "$PROJ/mise.local.toml"                     # the _.file line stays
  [ -z "$(env_of "$PROJ" DOTFILES_CANARY)" ]
}

@test "secret:rm: a name that isn't there exits 1" {
  add_canary
  cd "$PROJ" && run_task secret/rm usage_name=NOT_THERE
  [ "$status" -eq 1 ]
}

@test "secret:add --global: writes the local folder's mise.keys.json, and mise sees the key from any folder" {
  mkdir -p "$HOME/.config/mise"; ln -s "$LO/mise.toml" "$HOME/.config/mise/config.local.toml" # as local:init links it
  printf '# this Mac\n[env]\nMACHINE = "yes"\n' > "$LO/mise.toml"
  mkdir "$BATS_TEST_TMPDIR/plain"; cd "$BATS_TEST_TMPDIR/plain"
  run_task secret/add usage_name=GLOBAL_CANARY usage_global=true <<<"$VALUE"
  [ "$status" -eq 0 ]
  [ "$(stat -f %Lp "$LO/mise.keys.json")" = 600 ]
  grep -qF "_.file = { path = \"$LO/mise.keys.json\", redact = true }" "$LO/mise.toml"
  [ "$(env_of "$BATS_TEST_TMPDIR/plain" GLOBAL_CANARY)" = "$VALUE" ]
  [ "$(env_of "$PROJ" GLOBAL_CANARY)" = "$VALUE" ]
  [ "$(env_of "$PROJ" MACHINE)" = yes ]
  cd "$BATS_TEST_TMPDIR/plain" && run_task secret/ls usage_global=true
  [ "$output" = GLOBAL_CANARY ]
}
