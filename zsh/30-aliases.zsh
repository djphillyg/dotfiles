# 30-aliases.zsh: short commands.

# activate: turn on the Python virtual environment in this folder, making it first if needed.
alias activate='if [ ! -d ".venv" ]; then python3 -m venv .venv && uv pip install ipykernel; fi && source .venv/bin/activate'

# awake: keep the Mac and its screen awake for 12 hours (`awake off` stops, `awake status` asks).
# The work is in tmux-awake.sh, so tmux's prefix A can run the same thing.
alias awake='~/.config/tmux/tmux-awake.sh'

# code: open VS Code; with no arguments, open the current folder.
code() { command code "${@:-.}" }

# clear: also wipe the scrollback, not just the screen. No terminfo entry here (not kitty's, not
# tmux's) tells `clear` how, so print the codes directly: cursor home, clear the screen, and CSI 3J,
# which clears the scrollback. tmux treats CSI 3J as "clear this pane's history".
alias clear='printf "\033[H\033[2J\033[3J"'

# REPOS: where your repos live, for scripts and `cd $REPOS/<name>`.
export REPOS=~/repos

# The editor programs open when they need text from you: git and jj for a commit message, yazi
# for a text file, `crontab -e` and the like. micro: ctrl+s saves, ctrl+q quits.
export EDITOR=micro VISUAL=micro
