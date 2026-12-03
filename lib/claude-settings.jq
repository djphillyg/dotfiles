# lib/claude-settings.jq: the jq functions that tasks/claude/settings and doctor share, to build
# ~/.claude/settings.json and to tell whether it has changed. Load it with
#   jq -L "$root/lib" 'include "claude-settings"; …'
# Ported from Setup A's make.sh. A path is printed as jq writes it (.permissions.deny), never with
# its value: settings can hold environment values.

# merge($a; $b): $b laid over $a. Objects merge key by key; lists are joined, each item kept
# once (so two deny lists or two hook lists add up); for any other value, $b wins.
def merge($a; $b):
  if ($a | type) == "object" and ($b | type) == "object" then
    reduce ($b | keys_unsorted[]) as $k ($a;
      .[$k] = (if ($a | has($k)) then merge($a[$k]; $b[$k]) else $b[$k] end))
  elif ($a | type) == "array" and ($b | type) == "array" then
    reduce ($a + $b)[] as $x ([]; if any(.[]; . == $x) then . else . + [$x] end)
  else $b end;

# normalise: leave out what isn't a setting: the effort level /effort saves per model
# (modelSettings.<model>.effortLevel), and modelSettings itself once that leaves it empty.
def normalise:
  if (.modelSettings | type) == "object" then
    .modelSettings |= (with_entries(.value |= (if type == "object" then del(.effortLevel) else . end))
                       | with_entries(select(.value != {})))
    | if .modelSettings == {} then del(.modelSettings) else . end
  else . end;

# leaves: the path to every leaf. Objects are walked into; a list or a single value is one leaf.
def leaves:
  if type == "object" and length > 0 then
    keys_unsorted[] as $k | (.[$k] | leaves) as $p | [$k] + $p
  else [] end;

# at($p): the value at path $p (null if there's none), a list sorted, so order in it doesn't count.
def at($p): (try getpath($p) catch null) | if type == "array" then sort else . end;

# jqpath: a path written the jq way, e.g. .env.JJ_EDITOR or .enabledPlugins."name@market".
def jqpath:
  map(if test("^[A-Za-z_][A-Za-z0-9_]*$") then "." + . else "." + tojson end) | join("");

# differ($x; $y): each path, one per line, where $x and $y hold different values.
def differ($x; $y):
  [($x, $y) | leaves] | unique[] | select(length > 0)
  | . as $p | select(($x | at($p)) != ($y | at($p))) | jqpath;

# conflicts($last; $live; $merged): each path the live file changed since the last merge and the
# new merge doesn't already agree with: rewriting would lose those changes.
def conflicts($last; $live; $merged):
  [($last, $live) | leaves] | unique[] | select(length > 0)
  | . as $p
  | select(($last | at($p)) != ($live | at($p)) and ($merged | at($p)) != ($live | at($p)))
  | jqpath;
