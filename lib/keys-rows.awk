# lib/keys-rows.awk: KEYS.md's table rows, one per line, tab-separated:
#   <section> <TAB> <keys> <TAB> <what it does> <TAB> <kind>
# e.g. "tmux	prefix -	split down, in the same folder	mine". The section is the ## heading above
# the table, in lowercase ("vs code" for VS Code). The keys keep their own spelling, without the
# backticks; a \| in a cell (a literal |) comes out as |. Header and --- lines are left out, and so
# is any line that isn't a table row. `keys` and `mise run keys:check` both read KEYS.md this way.

/^## / { section = tolower(substr($0, 4)); next }       # a new section: remember its name
/^\|/ {
  line = $0
  gsub(/\\\|/, "\001", line)                            # a literal \| becomes a placeholder first
  n = split(line, cell, "|")                            # cell[1] is empty: the line starts with |
  if (n < 5) next                                       # not a three-column row
  for (i = 2; i <= 4; i++) {
    gsub(/\001/, "|", cell[i])                          # the placeholder back to a plain |
    gsub(/`/, "", cell[i])                              # no backticks
    gsub(/^ +| +$/, "", cell[i])                        # no spaces at either end
  }
  if (cell[2] == "Keys" || cell[2] ~ /^-+$/) next       # the header row and the --- row
  print section "\t" cell[2] "\t" cell[3] "\t" cell[4]
}
