#!/usr/bin/env bats
# Tests for zsh/70-wt.zsh, the `wt` branch-session command. Each test gets a throwaway "origin"
# repo and a clone of it, app, standing in for a main checkout. tmux and tmuxinator are the fakes
# in tests/stubs: the fake tmuxinator records the session it "starts" in $STUB_TMUX_SESSIONS,
# and the fake tmux then says that session is running.

setup() {
  load helpers
  setup_home
  export GIT_AUTHOR_NAME=Test GIT_AUTHOR_EMAIL=test@example.com # who the test commits are by
  export GIT_COMMITTER_NAME=Test GIT_COMMITTER_EMAIL=test@example.com
  export STUB_TMUX_SESSIONS="$BATS_TEST_TMPDIR/sessions"; : > "$STUB_TMUX_SESSIONS" # none running
  # The global ignore list from the repo, as on this Mac: it hides .claude/worktrees/.
  mkdir -p "$HOME/.config/git"; cp "$DOTFILES_SRC/config/git/ignore" "$HOME/.config/git/ignore"

  local t; t="$(cd "$BATS_TEST_TMPDIR" && pwd -P)" # the real path: git prints real paths
  git init -q -b main "$t/seed"
  printf 'hello\n' > "$t/seed/README"
  git -C "$t/seed" add README && git -C "$t/seed" commit -q -m "first"
  git clone -q --bare "$t/seed" "$t/origin.git"
  git clone -q "$t/origin.git" "$t/app" # app's origin/HEAD is origin/main, as after a real clone
  APP="$t/app"
}

# wt <args…>: run wt in zsh, inside app (or $WT_DIR), with stdin from the caller.
wt() { run zsh -fc "source '$DOTFILES_SRC/zsh/70-wt.zsh'; cd '${WT_DIR:-$APP}' && wt $*"; }

# real_tmuxinator: the installed tmuxinator, not the fake in tests/stubs. (tmux stays the fake.)
real_tmuxinator() { type -ap tmuxinator | grep -v "^$DOTFILES_SRC/tests/stubs/" | head -1; }

worktree_count() { git -C "$APP" worktree list --porcelain | grep -c '^worktree '; }

@test "wt new: makes a git worktree under .claude/worktrees, / turned into -" {
  wt new feat/login
  [ "$status" -eq 0 ]
  dir="$APP/.claude/worktrees/feat-login"
  [ "$(git -C "$dir" rev-parse --abbrev-ref HEAD)" = feat/login ]            # on the new branch
  [ "$(git -C "$dir" rev-parse HEAD)" = "$(git -C "$APP" rev-parse origin/main)" ] # off origin/HEAD
  grep -qx "tmuxinator start default --no-attach" "$STUB_LOG"          # the layout, for this folder
  grep -qx "PROJECT_NAME=app-feat-login PROJECT_ROOT=$dir" "$STUB_LOG"
  grep -qx "tmux attach -t =app-feat-login" "$STUB_LOG"                    # outside tmux, it attaches
}

@test "wt new: inside tmux it switches to the session instead of attaching" {
  TMUX=/tmp/fake,1,0 wt new tidy
  [ "$status" -eq 0 ]
  grep -qx "tmux switch-client -t =app-tidy" "$STUB_LOG"
}

@test "wt new: the session name turns . and : into -, which tmux can't take" {
  wt new fix/v1.2
  [ "$status" -eq 0 ]
  [ -d "$APP/.claude/worktrees/fix-v1.2" ]
  grep -qx "tmux attach -t =app-fix-v1-2" "$STUB_LOG"
}

@test "wt new: adds the wt.prefix from git config to the branch, once" {
  git -C "$APP" config wt.prefix phil-
  wt new tidy
  [ "$status" -eq 0 ]
  [ "$(git -C "$APP/.claude/worktrees/phil-tidy" rev-parse --abbrev-ref HEAD)" = phil-tidy ]
  wt new phil-docs # already has it
  [ "$(git -C "$APP/.claude/worktrees/phil-docs" rev-parse --abbrev-ref HEAD)" = phil-docs ]
}

@test "wt new: in a jj colocated repo it's a git worktree, and git sees edits made there" {
  command -v jj >/dev/null || skip "no jj installed"
  (cd "$APP" && jj git init --colocate >/dev/null 2>&1)
  wt new feat/x
  [ "$status" -eq 0 ]
  dir="$APP/.claude/worktrees/feat-x"
  printf 'changed\n' > "$dir/README"
  [ "$(git -C "$dir" status --porcelain)" = " M README" ]                 # git sees the edit
  [[ "$(cd "$APP" && jj diff --summary)" != *worktrees* ]]                # jj in the main checkout doesn't take it in
  [[ "$(git -C "$APP" status --porcelain)" != *.claude* ]]                # nor does git there
}

@test "wt ls: lists a worktree Claude made" {
  git -C "$APP" worktree add -q -b worktree-tidy "$APP/.claude/worktrees/tidy" origin/main
  wt ls
  [ "$status" -eq 0 ]
  [[ "$output" == *"worktree-tidy"*"$APP/.claude/worktrees/tidy"* ]]
}

@test "wt ls: shows which have a session running and which have changed files" {
  wt new busy
  git -C "$APP" worktree add -q -b quiet "$APP/.claude/worktrees/quiet" origin/main
  printf 'x\n' > "$APP/.claude/worktrees/quiet/new-file"
  wt ls
  [ "$status" -eq 0 ]
  printf '%s\n' "$output" | grep -E '^busy +running +- '
  printf '%s\n' "$output" | grep -E '^quiet +- +yes '
}

@test "wt open: reuses the branch's existing worktree instead of making another" {
  wt new feat/x
  : > "$STUB_TMUX_SESSIONS" # its session has ended since
  wt open feat/x
  [ "$status" -eq 0 ]
  [ "$(worktree_count)" -eq 2 ]                                             # app and feat-x, no third
  [ "$(grep -c '^PROJECT_NAME=app-feat-x PROJECT_ROOT=.*/feat-x$' "$STUB_LOG")" -eq 2 ] # the layout again, same folder
  wt open feat-x # by folder name: the session runs now, so no new start
  [ "$status" -eq 0 ]
  [ "$(grep -c '^tmuxinator start' "$STUB_LOG")" -eq 2 ]
  [ "$(grep -c '^tmux attach -t =app-feat-x$' "$STUB_LOG")" -eq 3 ]
}

@test "wt new: a branch that already has a worktree opens it" {
  wt new feat/x
  wt new feat/x
  [ "$status" -eq 0 ]
  [ "$(worktree_count)" -eq 2 ]
}

@test "wt close: won't remove a worktree with changed files unless confirmed" {
  wt new feat/x
  dir="$APP/.claude/worktrees/feat-x"
  printf 'changed\n' > "$dir/README"
  wt close feat/x <<< "n"
  [ "$status" -ne 0 ]
  [ -d "$dir" ]                                                            # still there
  ! grep -q 'kill-session' "$STUB_LOG"
  wt close feat/x <<< "y"
  [ "$status" -eq 0 ]
  [ ! -d "$dir" ]                                                          # gone
  ! git -C "$APP" rev-parse --verify --quiet refs/heads/feat/x             # and so is its branch
  grep -qx "tmux kill-session -t =app-feat-x" "$STUB_LOG"
}

@test "wt close: refuses to close the main checkout" {
  wt close main
  [ "$status" -ne 0 ]
  [[ "$output" == *"main checkout"* ]]
  [ -d "$APP" ]
}

@test "wt prune: shows the skill's dry run, and applies it only after yes" {
  wt new feat/x
  # A fake prune script where the skill's would be: it logs how it was run, and --apply removes feat-x.
  s="$HOME/.claude/skills/prune-merged-worktrees/scripts"; mkdir -p "$s"
  printf '%s\n' '#!/bin/bash' 'echo "prune_worktrees.sh $*" >> "$STUB_LOG"' \
    'echo "REMOVE  feat-x  feat/x  merged"' \
    '[ "${1:-}" = --apply ] && git worktree remove "$(git rev-parse --path-format=absolute --git-common-dir)/../.claude/worktrees/feat-x"' \
    'exit 0' > "$s/prune_worktrees.sh"
  wt prune <<< "n"
  [[ "$output" == *"REMOVE  feat-x"* ]]                                     # the dry run's table
  grep -qx "prune_worktrees.sh " "$STUB_LOG"
  ! grep -q -- '--apply' "$STUB_LOG"
  wt prune <<< "y"
  [ "$status" -eq 0 ]
  grep -qx "prune_worktrees.sh --apply" "$STUB_LOG"
  grep -qx "tmux kill-session -t =app-feat-x" "$STUB_LOG"                 # its session goes too
}

@test "wt layout: sets the repo's layout, which wt new then starts" {
  wt layout review
  [ "$status" -eq 0 ]
  [ "$(git -C "$APP" config --get wt.layout)" = review ]
  wt new tidy
  grep -qx "tmuxinator start review --no-attach" "$STUB_LOG"
}

@test "the default layout: work has Claude and yazi side by side; shell is a plain shell" {
  [ -n "$(real_tmuxinator)" ] || skip "no tmuxinator installed"
  # debug prints the tmux commands the layout would run, and runs none of them.
  run env PROJECT_NAME=app-feat-x PROJECT_ROOT="$APP" \
    "$(real_tmuxinator)" debug -p "$DOTFILES_SRC/config/tmuxinator/default.yml"
  [ "$status" -eq 0 ]
  printf '%s\n' "$output" | grep -qx "cd $APP"                                      # root: PROJECT_ROOT
  printf '%s\n' "$output" | grep -qE '^ *tmux new-session -d -s app-feat-x -n work$'   # name: PROJECT_NAME
  printf '%s\n' "$output" | grep -qE '^ *tmux new-window .* -n shell$'
  printf '%s\n' "$output" | grep -qE '^ *tmux select-layout -t app-feat-x:[0-9]+ main-vertical$'
  printf '%s\n' "$output" | grep -qE '^ *tmux send-keys -t app-feat-x:[0-9]+\.[0-9]+ claude C-m$'
  printf '%s\n' "$output" | grep -qE '^ *tmux send-keys -t app-feat-x:[0-9]+\.[0-9]+ yazi C-m$'
  printf '%s\n' "$output" | grep -qF 'mise install --yes'                            # the first start
}

@test "the default layout: a bare tmuxinator start names the session after the folder" {
  [ -n "$(real_tmuxinator)" ] || skip "no tmuxinator installed"
  cd "$APP"
  run env -u PROJECT_NAME -u PROJECT_ROOT "$(real_tmuxinator)" debug -p "$DOTFILES_SRC/config/tmuxinator/default.yml"
  [ "$status" -eq 0 ]
  printf '%s\n' "$output" | grep -qE '^ *tmux new-session -d -s app -n work$'
}

@test "this Mac's git config gives wt's branches the phil- prefix" {
  [ "$(git config -f "$DOTFILES_SRC/config/git/config" --get wt.prefix)" = phil- ]
}
