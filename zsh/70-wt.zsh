# 70-wt.zsh: `wt`, branch sessions. A branch session is a branch folder in
# <main checkout>/.claude/worktrees/ plus a tmux session that
# runs the layout in ~/.config/tmuxinator/default.yml: Claude on the left, yazi on the right, a
# shell in window 2. Ported from Setup A's zsh/worktree.zsh.
#
#   wt new <branch>    make the branch, off origin's default branch, and its folder; start its
#                      session and switch to it. / in the branch becomes - in the folder's name.
#                      With `git config wt.prefix phil-`, `wt new tidy` makes the branch phil-tidy.
#   wt open [name]     go to a branch folder's session, starting it if it isn't running. name is
#                      a branch or a folder name; anything else, or nothing, picks with fzf.
#   wt ls              every branch folder: its branch, whether its session runs, whether its
#                      files have changed (also what plain `wt` does)
#   wt close [name]    remove a branch folder and its branch, and end its session. It asks first
#                      if files have changed or the branch isn't merged.
#   wt prune           remove the branch folders whose work has merged, with the checks of the
#                      prune-merged-worktrees skill; shows them and asks first
#   wt layout [name]   set (or show) the tmuxinator layout this repo's sessions start
#
# A branch folder is a jj workspace in a jj repo, and a git worktree (where Claude Code puts its
# own) in a plain git repo. In a jj workspace, use jj; in a git worktree, use git: jj can't see a
# git worktree's edits. A jj workspace has no branch of its own: `wt ls` shows its name, and you
# name the bookmark when you push (`jj git push --named phil-<slug>=@`).
# Variables here are never called `path` or `status`: zsh ties `path` to $PATH, and `status` is $?.

# _wt_jj: true in a jj repo (any of its workspaces), where branch folders are jj workspaces.
_wt_jj() { jj root --ignore-working-copy >/dev/null 2>&1 }

# _wt_main: the main checkout's folder, from inside it or from any of its branch folders. In jj,
# that's the workspace named default. In git, the common dir is the main checkout's .git, which
# every worktree shares.
_wt_main() {
  local common
  if _wt_jj; then
    jj workspace root --name default --ignore-working-copy 2>/dev/null
    return
  fi
  common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || return 1
  print -r -- "${common:h}"
}

# _wt_session_name <folder>: the tmux session for a branch folder, <repo>-<folder name>, e.g.
# dotfiles-feat-login. . and : become -, since tmux reads them as window and pane separators.
_wt_session_name() {
  local main name
  main=$(_wt_main) || return 1
  name="${main:t}-${1:t}"
  print -r -- "${name//[.:]/-}"
}

# _wt_default_branch: origin's default branch (main, usually), from origin/HEAD, which a clone sets.
_wt_default_branch() {
  local ref
  if ref=$(git symbolic-ref --quiet refs/remotes/origin/HEAD 2>/dev/null); then
    print -r -- "${ref#refs/remotes/origin/}"
  else
    git remote show origin 2>/dev/null | awk '/HEAD branch/ { print $NF }' # asks origin itself
  fi
}

# _wt_list: one line per branch folder, "<branch><Tab><folder>", the main checkout first. In jj
# it's each workspace's name and folder (default first); in git it's git's own worktree list, so
# the ones Claude Code made are in it too.
_wt_list() {
  if _wt_jj; then
    jj workspace list --ignore-working-copy -T 'name ++ "\t" ++ self.root() ++ "\n"' |
      sort -t$'\t' -k1,1 | awk -F'\t' '$1 == "default" { print; next } { rest = rest $0 "\n" } END { printf "%s", rest }'
    return
  fi
  git worktree list --porcelain | awk '
    /^worktree / { dir = substr($0, 10); branch = "(detached)" }
    /^branch /   { branch = substr($0, 8); sub(/^refs\/heads\//, "", branch) }
    /^$/         { if (dir != "") print branch "\t" dir; dir = "" }
    END          { if (dir != "") print branch "\t" dir }
  '
}

# _wt_find <name>: the _wt_list line whose branch, last part of the branch (after its last /)
# or folder name is exactly <name>.
_wt_find() {
  _wt_list | awk -F'\t' -v q="$1" '
    { last = $1; sub(/.*\//, "", last); leaf = $2; sub(/.*\//, "", leaf) }
    $1 == q || last == q || leaf == q { print; exit }
  '
}

# _wt_resolve <query> <prompt> [autoselect]: pick a worktree. An exact name wins outright;
# anything else becomes fzf's starting search, so `wt open logn` still finds feat/login, and no
# query lists them all. autoselect takes a single fuzzy match without asking; close leaves it
# off, so a typo never picks a folder to delete.
_wt_resolve() {
  local query=$1 prompt=$2 autoselect=$3 sel rc
  if [[ -n $query ]]; then
    sel=$(_wt_find "$query")
    [[ -n $sel ]] && { print -r -- "$sel"; return 0 }
  fi
  if ! (( $+commands[fzf] )); then
    print -u2 "wt: no branch folder named '$query' (with fzf installed, wt matches loosely)"
    return 1
  fi
  # --nth=1 searches the branch only; the folder still shows. --exit-0: no match, no picker.
  local -a opts
  opts=(--delimiter='\t' --nth=1 --height=40% --reverse --prompt="$prompt " --query="$query" --exit-0)
  [[ -n $autoselect ]] && opts+=(--select-1)
  sel=$(_wt_list | fzf "${opts[@]}")
  rc=$?
  case $rc in
    0)   ;;
    1)   print -u2 "wt: no branch folder matches '$query'"; return 1 ;;
    130) return 1 ;; # Esc or Ctrl-C in fzf: you backed out, so nothing to say
    *)   print -u2 "wt: fzf exited with status $rc"; return 1 ;;
  esac
  print -r -- "$sel"
}

# _wt_changed <name> <folder>: true if the branch folder has edits. jj: its working-copy change
# isn't empty (jj -R snapshots that folder first, so new edits count). git: git status lists files.
_wt_changed() {
  if _wt_jj; then
    [[ $(jj -R "$2" log -r @ --no-graph -T 'if(empty, "", "yes")' 2>/dev/null) == yes ]]
  else
    [[ -n $(git -C "$2" status --porcelain 2>/dev/null | head -1) ]]
  fi
}

# _wt_unmerged <name>: jj only. The workspace's changes that aren't in trunk() and aren't empty,
# one line each; nothing when all its work is in trunk.
_wt_unmerged() {
  jj log --ignore-working-copy --no-graph -r "(::\"$1\"@ ~ ::trunk()) ~ empty()" \
    -T 'change_id.short() ++ "  " ++ if(description, description.first_line(), "(no description)") ++ "\n"' 2>/dev/null
}

# _wt_yes <question>: ask, and succeed only if the answer starts with y. It reads a whole line
# (y, then Enter), so an answer can also come from a pipe.
_wt_yes() {
  local reply
  print -rn -- "$1 [y/N] "
  read -r reply || reply=""
  [[ $reply == [yY]* ]]
}

# _wt_here: the _wt_list line for the branch you're in: the branch folder that holds this folder,
# or else (inside tmux) the branch whose session this is. The main checkout doesn't count. Prints
# nothing if neither.
_wt_here() {
  local main here line dir best=""
  main=$(_wt_main) || return 1
  here=${PWD:A}
  while IFS= read -r line; do
    dir=${${line#*$'\t'}:A}
    [[ $dir == ${main:A} ]] && continue                       # the main checkout
    if [[ $here == $dir || $here == $dir/* ]]; then best=$line; break; fi
  done < <(_wt_list)
  if [[ -z $best && -n $TMUX ]]; then                         # not in a branch folder: try the session
    local session
    session=$(tmux display-message -p '#{session_name}' 2>/dev/null)
    while IFS= read -r line; do
      dir=${line#*$'\t'}
      [[ ${dir:A} == ${main:A} ]] && continue
      [[ $(_wt_session_name "$dir") == $session ]] && { best=$line; break; }
    done < <(_wt_list)
  fi
  [[ -n $best ]] && print -r -- "$best"
}

# _wt_ensure_work <session> <folder>: make the session's current window one with Claude on the
# left and yazi on the right, both in the branch folder. If a window like that exists, it's
# picked. If not (yazi was quit, which closes its pane, or the Claude pane went to another
# folder), a fresh window named work is added the way default.yml builds it. Nothing already in
# the session is closed, moved or resized.
_wt_ensure_work() {
  local session=$1 dir=${2:A} win ids cpane ypane
  # A window counts when it has both: a Claude pane (the program shows as claude or as Claude's
  # version number, like 2.1.339) and a yazi pane (yazi, or micro opened from yazi), each in the
  # branch folder or below it.
  win=$(tmux list-panes -s -t "=$session" -F '#{window_id}	#{pane_current_command}	#{pane_current_path}' 2>/dev/null |
    awk -F'\t' -v d="$dir" '
      index($3 "/", d "/") == 1 {
        if ($2 ~ /^(yazi|micro)$/) y[$1] = 1
        else if ($2 ~ /^(claude|[0-9]+\.[0-9]+\.[0-9]+)$/) c[$1] = 1
      }
      END { for (w in y) if (w in c) { print w; exit } }')
  if [[ -z $win ]]; then
    ids=$(tmux new-window -d -P -F '#{window_id} #{pane_id}' -t "=$session:" -n work -c "$dir") || return 1
    win=${ids% *}; cpane=${ids#* }
    ypane=$(tmux split-window -d -h -P -F '#{pane_id}' -t "$cpane" -c "$dir") || return 1
    tmux send-keys -t "$cpane" claude Enter               # the claude function: resumes the folder's conversation
    tmux send-keys -t "$ypane" yazi Enter                 # the file browser
    tmux select-layout -t "$win" main-vertical            # Claude big on the left, as default.yml
    tmux select-pane -t "$cpane"
    print -r -- "wt: the layout was gone from $session, so it has a fresh work window (the old windows are as they were)"
  fi
  tmux select-window -t "$win"
}

# _wt_start <folder>: switch to the folder's session, starting the layout first if it isn't
# running; if it's running with the default layout, make sure Claude and yazi are there
# (_wt_ensure_work). Inside tmux it switches this client; outside, it attaches.
_wt_start() {
  local dir=$1 session layout
  session=$(_wt_session_name "$dir") || return 1
  layout=$(git -C "$(_wt_main)" config --get wt.layout 2>/dev/null) # `wt layout` sets it, per repo
  layout=${layout:-default}
  if tmux has-session -t "=$session" 2>/dev/null; then # = : this exact name, not a prefix
    [[ $layout == default ]] && _wt_ensure_work "$session" "$dir" # only the default layout is known
  else
    if ! (( $+commands[tmuxinator] )); then
      print -u2 "wt: tmuxinator isn't installed (it's in the Brewfile: mise run brew:install)"
      return 1
    fi
    PROJECT_ROOT="$dir" PROJECT_NAME="$session" tmuxinator start "$layout" --no-attach || return 1
    # A layout whose name: doesn't read PROJECT_NAME starts a session under another name.
    if ! tmux has-session -t "=$session" 2>/dev/null; then
      print -u2 "wt: the '$layout' layout started no session named '$session'"
      print -u2 "wt: its name: and root: must read PROJECT_NAME and PROJECT_ROOT, as default.yml's do"
      return 1
    fi
  fi
  if [[ -n $TMUX ]]; then
    tmux switch-client -t "=$session"
  else
    tmux attach -t "=$session"
  fi
}

_wt_new() {
  local branch=$1 main prefix found base dir
  [[ -n $branch ]] || { print -u2 "usage: wt new <branch>"; return 1 }
  main=$(_wt_main) || { print -u2 "wt: not in a git or jj repo"; return 1 }
  prefix=$(git -C "$main" config --get wt.prefix 2>/dev/null)
  [[ -n $prefix && $branch != $prefix* ]] && branch=$prefix$branch # phil-, once
  # A branch that already has a folder: open that one instead of making another.
  found=$(_wt_list | awk -F'\t' -v b="$branch" '$1 == b { print $2; exit }')
  if [[ -n $found ]]; then
    print "wt: $branch already has a branch folder; opening it"
    _wt_start "$found"
    return
  fi
  dir="$main/.claude/worktrees/${branch//\//-}"
  if _wt_jj; then
    # jj: fetch, then a new workspace named for the folder, its first change on top of trunk()
    # (origin's default branch). The main checkout isn't touched.
    jj git fetch --quiet 2>/dev/null || print -u2 "wt: jj git fetch failed; starting from this Mac's copy of trunk()"
    jj workspace add --quiet --name "${dir:t}" -r 'trunk()' -m "$branch" "$dir" || return 1
    print "wt: workspace ${dir:t}; push it with: jj git push --named $branch=@"
    _wt_start "$dir"
    return
  fi
  base=$(_wt_default_branch)
  [[ -n $base ]] || { print -u2 "wt: can't tell origin's default branch (git remote set-head origin --auto sets it)"; return 1 }
  git fetch --quiet origin "$base" || return 1 # start from origin's latest, not this Mac's copy
  # -b: a new branch, at origin/<base>; the main checkout isn't touched. --no-track: its
  # upstream isn't origin/main; `git push` (push.default = current) pushes it under its own name.
  git worktree add --quiet --no-track -b "$branch" "$dir" "origin/$base" || return 1
  _wt_start "$dir"
}

_wt_open() {
  local sel dir
  _wt_main >/dev/null || { print -u2 "wt: not in a git or jj repo"; return 1 }
  if [[ -z $1 ]]; then sel=$(_wt_here); fi                    # no name: the branch you're in, if any
  [[ -n $sel ]] || sel=$(_wt_resolve "$1" "open>" autoselect) || return 1
  dir=${sel#*$'\t'}
  [[ -d $dir ]] || { print -u2 "wt: $dir is gone (git worktree prune drops it from the list)"; return 1 }
  _wt_start "$dir"
}

_wt_ls() {
  local branch dir running changed
  _wt_main >/dev/null || { print -u2 "wt: not in a git or jj repo"; return 1 }
  printf '%-30s %-8s %-8s %s\n' BRANCH SESSION CHANGED FOLDER
  _wt_list | while IFS=$'\t' read -r branch dir; do
    running=-
    tmux has-session -t "=$(_wt_session_name "$dir")" 2>/dev/null && running=running
    changed=-
    _wt_changed "$branch" "$dir" && changed=yes
    printf '%-30s %-8s %-8s %s\n' "$branch" "$running" "$changed" "${dir/#$HOME/~}"
  done
}

_wt_close() {
  local sel branch dir main session base delete=-d
  local -a force
  main=$(_wt_main) || { print -u2 "wt: not in a git or jj repo"; return 1 }
  sel=$(_wt_resolve "$1" "close>") || return 1
  branch=${sel%%$'\t'*}
  dir=${sel#*$'\t'}
  if [[ $dir == $main ]]; then
    print -u2 "wt: $dir is the main checkout; wt close only removes branch folders"
    return 1
  fi
  session=$(_wt_session_name "$dir")
  if _wt_jj; then
    _wt_close_jj "$branch" "$dir" "$main" "$session"
    return
  fi
  # Changed files would be lost for good, so ask first.
  if [[ -n $(git -C "$dir" status --porcelain 2>/dev/null | head -1) ]]; then
    git -C "$dir" status --short
    _wt_yes "wt: $dir has the changes above. Remove it, and lose them?" || return 1
    force=(--force)
  fi
  # A branch that isn't in origin's default branch may hold the only copy of its commits. (A
  # squash-merged PR's branch looks unmerged here too, so this asks rather than refuses.)
  # wt prune sets WT_ASSUME_YES, having asked once for the whole list.
  base=$(_wt_default_branch)
  if [[ $branch != "(detached)" ]] && ! git merge-base --is-ancestor "$branch" "origin/$base" 2>/dev/null; then
    if (( ${WT_ASSUME_YES:-0} )) || _wt_yes "wt: $branch isn't merged into origin/$base. Delete it anyway?"; then
      delete=-D
    else
      return 1
    fi
  fi
  [[ $PWD/ == $dir/* ]] && cd "$main" # never sit inside the folder being removed
  git worktree remove "${force[@]}" "$dir" || return 1
  if [[ $branch != "(detached)" ]]; then
    git branch $delete "$branch" >/dev/null || return 1
  fi
  # Last, so that ending the session wt runs in doesn't cut it short.
  tmux kill-session -t "=$session" 2>/dev/null
  print "wt: closed $branch"
}

# _wt_close_jj <name> <folder> <main> <session>: close a jj workspace. Nothing is lost: jj keeps
# every change, so the work stays in `jj log` and can be picked up again with `jj new <change>`.
# It asks first if the workspace has work that isn't in trunk(). The folder goes to the Trash
# (it may hold ignored files, like a .env), and its last change is abandoned if it has no edits.
_wt_close_jj() {
  local name=$1 dir=$2 main=$3 session=$4 work cid leftover
  jj -R "$dir" status >/dev/null 2>&1   # snapshot the folder's latest edits into its change first
  work=$(_wt_unmerged "$name")
  if [[ -n $work ]]; then
    print -r -- "$work"
    if ! (( ${WT_ASSUME_YES:-0} )) && ! _wt_yes "wt: $name has the changes above, not in trunk(). They stay in jj log. Close the folder?"; then
      return 1
    fi
  fi
  cid=$(jj log --ignore-working-copy --no-graph -r "\"$name\"@" -T 'change_id' 2>/dev/null)
  leftover=$(jj log --ignore-working-copy --no-graph -r "\"$name\"@" -T 'if(empty, "yes")' 2>/dev/null)
  [[ $PWD/ == $dir/* ]] && cd "$main" # never sit inside the folder being removed
  jj -R "$main" workspace forget "$name" || return 1
  [[ $leftover == yes && -n $cid ]] && jj -R "$main" abandon --quiet "$cid" 2>/dev/null
  mv "$dir" ~/.Trash/"${dir:t}-$(date +%Y%m%d-%H%M%S)" || return 1 # to the Trash, not deleted
  # Last, so that ending the session wt runs in doesn't cut it short.
  tmux kill-session -t "=$session" 2>/dev/null
  print "wt: closed $name (its folder is in the Trash; its changes stay in jj log)"
}

# wt prune in a jj repo: close every workspace (but default) whose work is all in trunk(), after
# showing the list and asking once.
_wt_prune_jj() {
  local name dir
  _wt_list | while IFS=$'\t' read -r name dir; do
    [[ $name == default ]] && continue
    [[ -z $(_wt_unmerged "$name") ]] && ! _wt_changed "$name" "$dir" && print -r -- "$name"$'\t'"$dir"
  done > "${TMPDIR:-/tmp}/wt-prune.$$"
  if [[ ! -s "${TMPDIR:-/tmp}/wt-prune.$$" ]]; then
    print "wt: no workspace has all its work in trunk(); nothing to prune"
    rm -f "${TMPDIR:-/tmp}/wt-prune.$$"; return 0
  fi
  print "wt: these workspaces have all their work in trunk():"
  cut -f1 "${TMPDIR:-/tmp}/wt-prune.$$" | sed 's/^/  /'
  if _wt_yes "wt: close them?"; then
    while IFS=$'\t' read -r name dir; do
      WT_ASSUME_YES=1 _wt_close_jj "$name" "$dir" "$(_wt_main)" "$(_wt_session_name "$dir")"
    done < "${TMPDIR:-/tmp}/wt-prune.$$"
  fi
  rm -f "${TMPDIR:-/tmp}/wt-prune.$$"
}

# wt prune hands the decision to the prune-merged-worktrees skill's script, which checks each
# branch folder's PR on GitHub: it removes only folders whose work is already in the default
# branch, with no changes left. Its dry run shows the table; --apply does the REMOVE rows.
_wt_prune() {
  local script=~/.claude/skills/prune-merged-worktrees/scripts/prune_worktrees.sh main dir
  local -a before
  main=$(_wt_main) || { print -u2 "wt: not in a git or jj repo"; return 1 }
  if _wt_jj; then _wt_prune_jj; return; fi
  [[ -f $script ]] || { print -u2 "wt: no $script (the prune-merged-worktrees skill)"; return 1 }
  before=(${(f)"$(_wt_list | cut -f2)"}) # every folder, to see afterwards which went
  (cd "$main" && bash "$script") || return 1
  _wt_yes "wt: remove the REMOVE rows above?" || return 1
  (cd "$main" && bash "$script" --apply) || return 1
  for dir in $before; do
    [[ -d $dir ]] || tmux kill-session -t "=$(_wt_session_name "$dir")" 2>/dev/null
  done
  return 0
}

# wt layout <name>: this repo's sessions start ~/.config/tmuxinator/<name>.yml. It's stored in
# .git/config, which every branch folder shares and which is never committed.
_wt_layout() {
  local current
  _wt_main >/dev/null || { print -u2 "wt: not in a git or jj repo"; return 1 }
  if [[ -z $1 ]]; then
    current=$(git -C "$(_wt_main)" config --get wt.layout 2>/dev/null)
    print -r -- "${current:-default}"
    return 0
  fi
  git -C "$(_wt_main)" config wt.layout "$1" || return 1
  print "wt: this repo's sessions now start the '$1' layout"
  [[ -f ~/.config/tmuxinator/$1.yml ]] ||
    print "wt: there's no ~/.config/tmuxinator/$1.yml yet; copy default.yml there to make one"
  return 0
}

wt() {
  local cmd=${1:-ls}
  (( $# )) && shift
  case $cmd in
    new|n)    _wt_new "$@" ;;
    open|o)   _wt_open "$@" ;;
    ls|list)  _wt_ls ;;
    close|rm) _wt_close "$@" ;;
    prune)    _wt_prune ;;
    layout)   _wt_layout "$@" ;;
    *)        print -u2 "usage: wt new <branch> | open [name] | ls | close [name] | prune | layout [name]"; return 1 ;;
  esac
}

# Tab completion: the commands, then branch folders for open and close, layouts for layout.
_wt_comp_folders() {
  local -a names
  names=(${(f)"$(_wt_list 2>/dev/null | cut -f1)"})
  _describe -t worktrees 'branch folder' names -Q # -Q: a / in a branch name isn't quoted
}
_wt_comp_layouts() {
  local -a layouts
  layouts=(~/.config/tmuxinator/*.yml(N:t:r)) # the file names, without .yml
  _describe -t layouts 'layout' layouts
}
_wt() {
  local -a subcommands
  subcommands=(
    'new:make a branch and its folder, start its session, switch to it'
    'open:go to a branch folder'"'"'s session, starting it if needed'
    'ls:list the branch folders, with session and changes'
    'close:remove a branch folder and its branch, end its session'
    'prune:remove the branch folders whose work has merged'
    'layout:set or show this repo'"'"'s tmuxinator layout'
  )
  local curcontext=$curcontext state line
  _arguments -C '1: :->cmd' '*:: :->args'
  case $state in
    cmd)  _describe -t commands 'wt command' subcommands ;;
    args)
      case $words[1] in
        open|o|close|rm) _arguments '1:branch folder:_wt_comp_folders' ;;
        layout)          _arguments '1:layout:_wt_comp_layouts' ;;
      esac
      ;;
  esac
}
# compdef exists only once completion is set up (oh-my-zsh does it, before this file). An `if`,
# so sourcing this file without it still returns 0.
if (( $+functions[compdef] )); then
  compdef _wt wt
fi
