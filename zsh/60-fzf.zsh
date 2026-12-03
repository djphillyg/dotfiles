# 60-fzf.zsh: fuzzy search for history, files and folders (fzf), and jumping to folders you use
# (zoxide). Each one only loads if it's installed (the Brewfile has both).

# fzf's own key bindings and tab completion:
#   Ctrl-R  search your command history; Enter puts the command on the prompt
#   Ctrl-T  find a file below this folder and type its path
#   Alt-C   find a folder below this one and cd into it
# Only in a shell on a terminal (stdin and stdout), where there are keys to bind: in a script's
# `zsh -ic`, fzf's script would complain "can't change option: zle". The script `fzf --zsh`
# prints is saved and reused (cached_init, in cached-init.zsh), so fzf doesn't start each time.
if [[ -t 0 && -t 1 ]]; then cached_init fzf fzf --zsh; fi

# zoxide: `z dot` jumps to the folder you visit most whose path matches "dot"
# (~/repos/dotfiles, once you've been there). `zi` picks from a list. It learns as you cd.
cached_init zoxide zoxide init zsh  # its script, saved and reused like fzf's; nothing if zoxide isn't installed
