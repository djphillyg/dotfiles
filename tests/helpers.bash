# Shared helpers for the bats tests. Each test file loads them with `load helpers`.
# They keep every test away from the real home folder and the real tmux, Claude, brew and VS Code.

DOTFILES_SRC="$(cd "$BATS_TEST_DIRNAME/.." && pwd -P)" # the real repo root, where these tests live
REAL_HOME="${REAL_HOME:-$HOME}"                         # the real home folder, saved before setup_home moves HOME

# setup_home: give this test an empty, throwaway HOME and a clean environment.
setup_home() {
  export HOME="$BATS_TEST_TMPDIR/home" # an empty home folder that bats deletes after the test
  mkdir -p "$HOME"

  export MISE_DATA_DIR="$BATS_TEST_TMPDIR/mise/data"   # mise's installs, kept outside the test HOME
  export MISE_STATE_DIR="$BATS_TEST_TMPDIR/mise/state" # mise's trust records, likewise
  export MISE_CACHE_DIR="$BATS_TEST_TMPDIR/mise/cache" # mise's cache, likewise

  export PATH="$DOTFILES_SRC/tests/stubs:$PATH" # the fake tmux, tmuxinator, claude, brew and code come first
  export STUB_LOG="$BATS_TEST_TMPDIR/stub.log"  # where the fakes write one line per call

  # Variables from the shell running the tests that would change what a task does:
  unset TMUX TMUX_PANE CLAUDECODE TERM_PROGRAM KITTY_WINDOW_ID # "already in tmux / Claude / VS Code / kitty"
  unset JJ_CONFIG GIT_CONFIG_GLOBAL                            # point jj and git at a config file
  unset DOTFILES DOTFILES_MANIFEST LOCAL_OVERRIDES             # point the tasks at another repo or local folder
  unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_CACHE_HOME # would send ~/.config etc. outside HOME
  unset CLAUDE_CONFIG_DIR                                      # would send ~/.claude outside HOME

  cd "$HOME" || return 1
}

# run_task <task> [--flag…] [usage_x=value…] [arg…]: run a task file directly, under bats `run`.
#   <task> is a path under tasks/ or config/mise/tasks/ (brew/install), or a task name (brew:install).
#   DOTFILES (default: the real repo) is the repo the task works on; the task file comes from there
#   if it has one, else from the real repo.
#   Each --some-flag becomes usage_some_flag=true, the way mise passes it. Feed stdin with <<<, not a pipe.
run_task() {
  local dot="${DOTFILES:-$DOTFILES_SRC}" # the repo to take the task from
  local task="${1//:/\/}"                 # brew:install → brew/install
  shift
  local file dir
  # Repo tasks, then global tasks: from $DOTFILES first (a fixture repo may bring its own),
  # then from the real repo (a fixture repo with only files to link brings none).
  for dir in "$dot/tasks" "$dot/config/mise/tasks" "$DOTFILES_SRC/tasks" "$DOTFILES_SRC/config/mise/tasks"; do
    if [ -f "$dir/$task" ]; then file="$dir/$task"; break; fi
    if [ -f "$dir/$task/_default" ]; then file="$dir/$task/_default"; break; fi # tasks/local/_default is `local`
  done
  if [ -z "${file:-}" ]; then
    echo "run_task: no task '$task' in $dot" >&2
    return 2
  fi

  local -a vars=() args=()
  local a name
  for a in "$@"; do
    case "$a" in
      --*) name="${a#--}"; vars+=("usage_${name//-/_}=true") ;; # --dry-run → usage_dry_run=true
      usage_*=*) vars+=("$a") ;;                                # passed through as given
      *) args+=("$a") ;;                                        # anything else is a positional argument
    esac
  done

  run env DOTFILES="$dot" MISE_ORIGINAL_CWD="$PWD" "${vars[@]}" "$file" "${args[@]}"
}

# need_pty: skip this test where no pseudo-terminal can be opened, as in Claude's sandbox.
# script's own stdin is /dev/null: it fails when that is a socket, as in Claude's shell, and the
# command inside gets the new terminal either way.
need_pty() {
  script -q /dev/null true </dev/null >/dev/null 2>&1 ||
    skip "needs a terminal: run \`mise run test\` in your own pane"
}
