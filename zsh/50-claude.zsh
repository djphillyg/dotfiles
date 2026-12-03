# 50-claude.zsh: plain `claude` picks up this folder's last conversation.

# claude [args…]
#   no arguments      resume this folder's last conversation (`claude --continue`) if it has
#                     one; otherwise start a new one
#   --new (anywhere)  start a new conversation; any other arguments pass through
#   anything else     passed through unchanged
# Inside tmux, the window is named claude:<folder> while Claude runs, unless the window has a name
# of its own (a layout turns automatic-rename off to keep its names).
# It runs Claude once, whatever happens: Ctrl-C (exit 130) never starts a second one.
claude() {
  local -a args convs
  local renamed=0 rc
  if (( $# == 0 )); then
    # Claude Code keeps each folder's conversations, one .jsonl file each, in
    # ~/.claude/projects/<the folder's full path with every character but letters and digits
    # turned into ->/. ${PWD:A} is the path with symlinks resolved, as Claude sees it.
    convs=( "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects/${${PWD:A}//[^A-Za-z0-9]/-}"/*.jsonl(N[1]) )
    (( $#convs )) && args=(--continue)
  else
    args=( "${(@)@:#--new}" )   # every argument except --new
  fi
  if [[ -n "$TMUX" && "$(tmux display-message -p '#{automatic-rename}' 2>/dev/null)" == 1 ]]; then
    tmux rename-window -- "claude:${PWD:t}" && renamed=1  # e.g. claude:config-files
  fi
  command claude "${args[@]}"
  rc=$?
  # Renaming turned automatic-rename off; turn it back on so the name follows the program again.
  (( renamed )) && tmux set-window-option automatic-rename on >/dev/null 2>&1
  return $rc
}

# Two typos that turn up in your shell history.
alias cladue=claude laude=claude
