# 75-prompt.zsh: the prompt's `git:(…)` part, in a jj repo. jj leaves git's HEAD detached, so
# oh-my-zsh's git prompt shows a commit hash there, like git:(8743c78). In a jj repo this shows
# the nearest bookmark instead, like git:(main). Anywhere else, the usual git branch.
#
# oh-my-zsh builds that part in _omz_git_prompt_info, in the background (its async prompt), so
# the jj call below never makes the prompt wait. This file replaces that function and keeps the
# original as _omz_git_prompt_info_git, for repos without jj.

(( $+functions[_omz_git_prompt_info] )) || return 0  # no oh-my-zsh git prompt: nothing to change

functions -c _omz_git_prompt_info _omz_git_prompt_info_git  # keep oh-my-zsh's own version

_omz_git_prompt_info() {
  # Is this folder in a jj repo? Look for a .jj folder here or above, in zsh itself, so a
  # folder outside jj costs no program start at all.
  local dir=$PWD
  while [[ ! -d $dir/.jj && $dir != / ]]; do dir=${dir:h}; done  # up one folder at a time
  if [[ -d $dir/.jj ]] && (( $+commands[jj] )); then
    # The bookmarks on the newest commit below the working copy that has any (usually main,
    # or your phil-… bookmark). --ignore-working-copy: just read, never snapshot the folder.
    local names
    names=$(jj --ignore-working-copy --no-pager log --no-graph -r 'heads(::@ & bookmarks())' \
              -T 'local_bookmarks.map(|b| b.name()).join(" ")' 2>/dev/null)
    if [[ -n $names ]]; then
      # The theme's own wrapping: git:( … ) in robbyrussell's colours
      print -rn -- "${ZSH_THEME_GIT_PROMPT_PREFIX}${names}${ZSH_THEME_GIT_PROMPT_CLEAN}${ZSH_THEME_GIT_PROMPT_SUFFIX}"
      return 0
    fi
  fi
  _omz_git_prompt_info_git "$@"  # not jj, or no bookmark yet: oh-my-zsh's git version
}
