# lib/tasks.bash: helpers shared by the tasks. A task sources it after finding its own repo root:
#
#   root="$(cd "$(dirname "$0")" && pwd -P)"
#   while [ -n "$root" ] && [ ! -f "$root/manifest" ]; do root="${root%/*}"; done # up one folder at a time
#   # shellcheck source=lib/tasks.bash
#   . "$root/lib/tasks.bash"
#
# Plain bash 3.2 (macOS's /bin/bash): no associative arrays, no mapfile, no ${var,,}.
# The task must set `root` before sourcing.

[ -n "${root:-}" ] || { echo "no manifest found above this task, so no repo root" >&2; exit 2; }

# DOTFILES: the repo whose files get linked. Usually this repo; tests point it at a fixture.
DOTFILES="${DOTFILES:-$root}"
LOCAL_OVERRIDES="${LOCAL_OVERRIDES:-$HOME/.config/local-overrides}" # client and machine details, never in the repo

# The two flags every task that changes things takes. mise passes --dry-run as usage_dry_run=true.
dry_run="${usage_dry_run:-false}" # true: print what would happen, change nothing
force="${usage_force:-false}"     # true: move a real file that's in the way to the backups, then link

# say <ACTION> <text>: one output line, e.g. "LINK    ~/.zshrc".
say() { printf '%-7s %s\n' "$1" "$2"; }

# tilde <path>: the path with $HOME shown as ~, for output.
# shellcheck disable=SC2088 # a literal ~ is the point here: it's for display, never expanded
tilde() {
  case "$1" in
    "$HOME") printf '~\n' ;;
    "$HOME"/*) printf '~/%s\n' "${1#"$HOME"/}" ;;
    *) printf '%s\n' "$1" ;;
  esac
}

# run <command…>: run it, unless this is a dry run.
run() { [ "$dry_run" = true ] || "$@"; }

# tracked_files: the repo's tracked files, one per line, relative to $DOTFILES (A7).
# jj first: in a jj repo, `git ls-files` misses files that are new in the current change.
tracked_files() {
  local top
  top="$(cd "$DOTFILES" && pwd -P)"
  if [ "$(cd "$DOTFILES" && jj root 2>/dev/null)" = "$top" ]; then
    (cd "$DOTFILES" && jj file list 2>/dev/null) && return 0
  fi
  if [ "$(git -C "$DOTFILES" rev-parse --show-toplevel 2>/dev/null)" = "$top" ]; then
    git -C "$DOTFILES" ls-files 2>/dev/null && return 0
  fi
  # Not a repo (test fixtures): every file counts as tracked.
  (cd "$DOTFILES" && find . \( -name .git -o -name .jj \) -prune -o \( -type f -o -type l \) -print | sed 's|^\./||')
}

# is_tracked <repo path>: true if it's a tracked file, or a folder holding one. Needs $TRACKED,
# set once per run with TRACKED="$(tracked_files)".
is_tracked() {
  local nl='
'
  case "$nl$TRACKED$nl" in
    *"$nl$1$nl"* | *"$nl$1/"*) return 0 ;; # the file itself, or a file inside the folder
  esac
  return 1
}

# The dated folder this run's backups go in, so a .bak never sits where an app would load it.
# Named on the first backup, so a run with nothing to back up doesn't start `date`.
BACKUP_DIR=""

# backup_path <path>: move a real file or folder into this run's backup folder, keeping its
# path relative to ~. Returns 1 if something already sits at the backup path.
backup_path() {
  local from="$1" rel to
  [ -n "$BACKUP_DIR" ] || BACKUP_DIR="$HOME/.local/state/dotfiles/backups/$(date +%Y%m%d-%H%M%S)"
  case "$from" in "$HOME"/*) rel="${from#"$HOME"/}" ;; *) rel="${from#/}" ;; esac
  to="$BACKUP_DIR/$rel"
  if [ -e "$to" ] || [ -L "$to" ]; then
    say SKIP "$(tilde "$from") (its backup path $(tilde "$to") is taken; move it by hand)"
    return 1
  fi
  say BACKUP "$(tilde "$from") (to $(tilde "$to"))"
  run mkdir -p "${to%/*}"
  run mv "$from" "$to"
}

# made_dirs: folders this run made (or, in a dry run, would make), so each MKDIR prints once.
made_dirs=""

# ensure_dir <folder>: make it if it's missing, printing MKDIR once. A new ~/.ssh gets mode 700.
ensure_dir() {
  local dir="$1" new_ssh=no
  [ -d "$dir" ] && return 0
  case "$made_dirs" in *"|$dir|"*) return 0 ;; esac
  made_dirs="$made_dirs|$dir|"
  say MKDIR "$(tilde "$dir")/"
  [ -d "$HOME/.ssh" ] || new_ssh=yes
  run mkdir -p "$dir"
  if [ "$new_ssh" = yes ] && [ "$dry_run" != true ] && [ -d "$HOME/.ssh" ]; then
    chmod 700 "$HOME/.ssh" # ssh refuses a config folder others can read
  fi
  return 0
}

# link_one <target> <link path>: make <link path> a symlink to <target>.
#   OK when it's already right; repoints a link that points elsewhere; a real file in the way
#   is SKIP (returns 1) unless usage_force=true, which backs it up first. A dry run only prints.
link_one() {
  local target="$1" link="$2"
  if [ -L "$link" ]; then
    if [ "$(readlink "$link")" = "$target" ] ||
      [ "$(readlink -f "$link" 2>/dev/null)" = "$(readlink -f "$target")" ]; then
      say OK "$(tilde "$link")"
      return 0
    fi
    say LINK "$(tilde "$link") (was a link to $(readlink "$link"))"
    run ln -sfn "$target" "$link"
    return 0
  fi
  if [ -e "$link" ]; then
    if [ "$force" != true ]; then
      say SKIP "$(tilde "$link") (a real file or folder is in the way; --force moves it to the backups)"
      return 1
    fi
    backup_path "$link" || return 1
  else
    ensure_dir "${link%/*}"
  fi
  say LINK "$(tilde "$link")"
  run ln -s "$target" "$link"
}

# prune_in <folder>: remove links in <folder> that point into $DOTFILES at a path that's gone,
# such as a file the repo renamed or deleted. Real files and other links are left alone.
prune_in() {
  local dir="$1" entry dest
  [ -d "$dir" ] || return 0
  for entry in "$dir"/* "$dir"/.[!.]*; do
    [ -L "$entry" ] || continue
    [ -e "$entry" ] && continue
    dest="$(readlink "$entry")" # unresolved: macOS readlink -f gives up on a missing target
    case "$dest" in
      "$DOTFILES"/*)
        say PRUNE "$(tilde "$entry") (pointed at $dest, which is gone)"
        run rm "$entry"
        ;;
    esac
  done
  return 0
}

# brew_missing <Brewfile>: the Brewfile entries Homebrew hasn't installed, one name per line, read
# from `brew bundle check`. An outdated program counts as installed (--no-upgrade): updating it is
# `brew upgrade`'s job, not the Brewfile's. Returns 2, with brew's error on stderr, when brew can't
# read the Brewfile. HOMEBREW_NO_AUTO_UPDATE=1 stops brew fetching its updates first: a check that
# only reads doesn't need them, and in the sandbox brew can't take the lock to fetch them.
brew_missing() {
  local out
  out="$(HOMEBREW_NO_AUTO_UPDATE=1 brew bundle check --verbose --no-upgrade --file "$1" 2>&1)" || true # exits 1 when something is missing
  if printf '%s\n' "$out" | grep -q '^Error:'; then
    printf '%s\n' "$out" | grep '^Error:' >&2
    return 2
  fi
  printf '%s\n' "$out" | awk '$1 == "→" && /needs to be installed/ { print $3 }' # "→ Formula hello needs to be installed.", not "→ JSON API …" (a download)
}

# The two Brewfiles: the repo's, which every Mac with this setup gets, and the local folder's,
# with this Mac's own extras (`capture` writes it). brew reads one file at a time, so the brew
# tasks join them into one first.
BREWFILE="$DOTFILES/Brewfile"                # shared: edited by hand
LOCAL_BREWFILE="$LOCAL_OVERRIDES/Brewfile"   # this Mac only: written by `mise run capture`

# brewfiles_joined <out>: writes the repo's Brewfile into <out>, then the local one if it's there.
# Returns 2 when the repo's Brewfile is missing.
brewfiles_joined() {
  [ -f "$BREWFILE" ] || { echo "no $BREWFILE" >&2; return 2; }
  cat "$BREWFILE" > "$1"
  if [ -f "$LOCAL_BREWFILE" ]; then cat "$LOCAL_BREWFILE" >> "$1"; fi
}

# --- Claude's settings (for tasks/claude/settings and doctor; both run after brew:install, so jq
# is there). The jq functions are in lib/claude-settings.jq.

# claude_jq <jq args…>: jq, able to `include "claude-settings"`.
claude_jq() { jq -L "$root/lib" "$@"; }

# settings_json <file>: the file as JSON, without its // comment lines (a line whose first
# non-blank characters are //). Returns 1, saying why on stderr, if what's left isn't an object.
settings_json() {
  local out
  out="$(sed '/^[[:space:]]*\/\//d' "$1")"
  if ! printf '%s\n' "$out" | jq -e 'type == "object"' >/dev/null 2>&1; then
    echo "$(tilde "$1") isn't a JSON object (after leaving out its // lines)" >&2
    return 1
  fi
  printf '%s\n' "$out"
}

# claude_merge: the settings claude:settings writes: the repo's claude/settings.json with the
# local claude-settings.json laid over it. A missing local file counts as {}.
claude_merge() {
  local shared local_json
  shared="$(settings_json "$DOTFILES/claude/settings.json")" || return 1
  if [ -f "$LOCAL_OVERRIDES/claude-settings.json" ]; then
    local_json="$(settings_json "$LOCAL_OVERRIDES/claude-settings.json")" || return 1
  else
    local_json='{}'
  fi
  # shellcheck disable=SC2016 # $a and $b are jq's variables, not the shell's
  claude_jq -n --argjson a "$shared" --argjson b "$local_json" 'include "claude-settings"; merge($a; $b)'
}

# --- The secret tasks (secret:add, secret:ls, secret:rm)

# secret_files <global: true|false>: set KEYS (the keys file), CONF (the mise config that loads it)
# and REF (how the config's `_.file` line names the keys file) for the secret tasks.
#   global: $LOCAL_OVERRIDES/mise.keys.json, loaded by $LOCAL_OVERRIDES/mise.toml (mise reads that
#           everywhere, as ~/.config/mise/config.local.toml), named by its full path.
#   repo:   mise.local.keys.json in the main checkout of the git repo around $MISE_ORIGINAL_CWD
#           (the folder `mise run` was typed in), loaded by mise.local.toml beside it, named by
#           its file name, which mise finds next to the config. Branch folders sit below the main
#           checkout, so they get its keys too. Returns 1 outside a git repo.
# shellcheck disable=SC2034 # KEYS, CONF, REF and MAIN are for the task that calls this
secret_files() {
  if [ "$1" = true ]; then
    KEYS="$LOCAL_OVERRIDES/mise.keys.json"; CONF="$LOCAL_OVERRIDES/mise.toml"; REF="$KEYS"
    return 0
  fi
  local common
  common="$(git -C "${MISE_ORIGINAL_CWD:-$PWD}" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || return 1
  MAIN="$(dirname "$common")" # the main checkout: the folder holding the repo's .git
  KEYS="$MAIN/mise.local.keys.json"; CONF="$MAIN/mise.local.toml"; REF="mise.local.keys.json"
}

# secret_name_ok <name>: true if <name> can be an environment variable's name.
secret_name_ok() { [[ "$1" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; }
