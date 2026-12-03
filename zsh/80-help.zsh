# 80-help.zsh: a tip in each new shell, and `keys`, a search over the cheat sheet (KEYS.md).
#
# The tip: one line, picked at random from KEYS.md's "Learning now" list and from the local
# folder's `tips` file (one tip per line, for helpers that can't be named in the repo). It isn't
# shown in Claude's shells, VS Code's terminal, or when the output isn't a terminal.
if [[ -o interactive && -t 1 && -z ${CLAUDECODE:-} && $TERM_PROGRAM != vscode ]]; then
  () {
    local -a tips
    # "- `prefix z`: zoom" lines under "## Learning now", without the "- " and the backticks
    tips=(${(f)"$(awk '/^## Learning now/ { on = 1; next } /^## / { on = 0 }
                       on && /^- / { sub(/^- /, ""); gsub(/`/, ""); print }' "$DOTFILES/KEYS.md" 2>/dev/null)"})
    [[ -r ${LOCAL_OVERRIDES:-$HOME/.config/local-overrides}/tips ]] &&
      tips+=(${(f)"$(grep -v '^[[:space:]]*$' "${LOCAL_OVERRIDES:-$HOME/.config/local-overrides}/tips")"})
    (( $#tips )) && print -P "%F{cyan}tip:%f ${tips[RANDOM % $#tips + 1]//\%/%%}"  # %% : a % in a tip prints as is
  }
fi

# keys:
#
#   keys               every key, in fzf: type to narrow, Enter prints the row you pick
#   keys split down    starts with "split down" typed in, so the split-down row is on top
#
# When the output isn't a terminal (a pipe, a script), it prints every matching row instead.
# `mise run keys` does the same from any folder. Each line: the app, the keys, what they do.

keys() {
  local file="${KEYS_FILE:-$DOTFILES/KEYS.md}"            # the cheat sheet; KEYS_FILE points elsewhere
  [[ -r $file ]] || { print -u2 "keys: can't read $file"; return 1 }
  local rows
  # One aligned line per table row: "tmux     prefix -          split down, in the same folder".
  rows=$(awk -f "$DOTFILES/lib/keys-rows.awk" "$file" |
           awk -F'\t' '{ if ($1 == "branch sessions") $1 = "wt"; printf "%-8s  %-24s  %s\n", $1, $2, $3 }')
  if ! (( $+commands[fzf] )); then
    print -r -- "$rows" | grep -i -- "$*"                  # no fzf: a plain search
  elif [[ -t 1 ]]; then
    # --query: start with your words typed in. --no-sort keeps KEYS.md's order among equal matches.
    print -r -- "$rows" | fzf --query="$*" --height=60% --reverse --prompt='keys> ' --no-sort
  else
    print -r -- "$rows" | fzf --filter="$*"                # not a terminal: every match, no picker
  fi
}
