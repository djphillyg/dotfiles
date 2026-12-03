# 40-terminal.zsh: fix ssh in kitty. (Starting tmux in a new window is in tmux-start.zsh,
# which zshrc loads first.)

# ssh from kitty: kitty's terminal type, xterm-kitty, is missing on many remote machines, which
# then say "unknown terminal" and break full-screen programs. So inside kitty (and outside tmux,
# where TERM is tmux's own), ssh tells the remote machine it's xterm-256color, which every machine
# knows. The other fix is `kitten ssh`, which copies kitty's terminal type across instead.
if [[ "$TERM" == xterm-kitty ]]; then
  ssh() { TERM=xterm-256color command ssh "$@"; }  # `command` runs the real ssh, not this function
fi
