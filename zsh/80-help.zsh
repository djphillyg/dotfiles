# 80-help.zsh: `keys`, a search over the cheat sheet (KEYS.md).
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
