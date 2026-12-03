# 60-fzf.zsh: fuzzy search for history, files and folders (fzf), and jumping to folders you use
# (zoxide). Each one only loads if it's installed (the Brewfile has both).

# fzf's own key bindings and tab completion:
#   Ctrl-R  search your command history; Enter puts the command on the prompt
#   Ctrl-T  find a file below this folder and type its path
#   Alt-C   find a folder below this one and cd into it
# Only in a shell on a terminal (stdin and stdout), where there are keys to bind: in a script's
# `zsh -ic`, fzf's script would complain "can't change option: zle".
if [[ -t 0 && -t 1 ]] && command -v fzf >/dev/null; then source <(fzf --zsh); fi

# zoxide: `z conf` jumps to the folder you visit most whose path matches "conf"
# (~/repos/config-files, once you've been there). `zi` picks from a list. It learns as you cd.
if command -v zoxide >/dev/null; then eval "$(zoxide init zsh)"; fi
