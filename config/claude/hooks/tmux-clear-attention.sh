#!/bin/bash
# tmux-clear-attention.sh: Claude Code's UserPromptSubmit and PreToolUse hook. claude/settings.json
# runs it when you send a prompt and before each tool Claude uses. It takes the 🔴 off this
# Claude's tmux window, and cancels a pending flag from tmux-flag-on-stop.sh. That covers
# answering Claude without ever leaving its window, which the tmux side (going to a window)
# can't see. Outside tmux it does nothing. Ported from Setup A's dotfiles.

clear=~/.config/tmux/tmux-clear-flag.sh # does the clearing; `mise run install` links it there

[ -n "${TMUX_PANE:-}" ] || exit 0         # not in a tmux pane: nothing to clear
command -v tmux >/dev/null 2>&1 || exit 0 # no tmux to ask
[ -x "$clear" ] || exit 0                 # not installed: say nothing (this runs before every tool)

# The window this Claude's pane is in, as session:index.
target=$(tmux display-message -p -t "$TMUX_PANE" '#{session_name}:#{window_index}' 2>/dev/null) || exit 0
"$clear" "$target"
exit 0 # never report a failure to Claude
