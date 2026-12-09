# Keys

The cheat sheet: every key you set up, and the app defaults worth learning. `prefix ?` in tmux
opens it in a popup; `keys split` searches it. Kind `mine` means one of this repo's
config files binds it; `default` means the app does it out of the box.

How keys are written: `prefix X` means press the tmux prefix (Ctrl+Space), let go, then X.
`Alt+←` means hold Alt (Option) and press the left arrow. `cmd+t` is a kitty or VS Code key.

## Learning now

- `prefix |`: split this pane right
- `prefix -`: split this pane down
- `Alt+←`: go to the pane on the left (and `Alt+→`, `Alt+↑`, `Alt+↓`)
- `prefix z`: zoom this pane in and out
- `prefix d`: leave tmux and close the kitty window; the session keeps running, and `prefix s` from another session gets back to it (but closing the last kitty window ends all of tmux)
- `prefix Space`: the next window (`prefix Backspace` the previous one)
- `keys split down`: search this cheat sheet from any shell
- `prefix j`: jump to the next Claude waiting on you (a 🔴 window)
- `prefix D`: describe this session in a few words
- `prefix y`: copy a pane's ID (`%N`) for a skill that watches it
- `prefix X`: close this session, after asking
- `prefix A`: keep the Mac awake for 12 hours (again to stop)
- `mise run usage --review`: look at how you've used the setup this week, and pick an improvement
- `right-click` in yazi: a menu for new file or folder, rename, copy, paste, Trash and more
- `wt open`: in a branch, bring back its Claude + yazi layout if it's gone
- `Enter` in yazi: a text file opens in micro in a pane below yazi (`ctrl+q` closes it)
- `cmd+t` / `cmd+w` / `cmd+1`…`cmd+9`: new, close and go to tmux windows (kitty's tab keys now work tmux's windows)
- `prefix ?`: this cheat sheet
- `shift+enter`: a new line in Claude's prompt, instead of sending it
- `Ctrl+r`: search your command history

## kitty

| Keys | Does | Kind |
|---|---|---|
| `shift+enter` | send shift+enter's own code, so Claude gets "new line" inside tmux | mine |
| `cmd+t` | a new tmux window, in the folder you're in (the same as `prefix c`) | mine |
| `cmd+1` … `cmd+9` | go to tmux window 1 … 9 (the same as `prefix 1` … `prefix 9`) | mine |
| `cmd+n` | a new window, in the folder you're in | mine |
| `cmd+k` | clear the screen and the scrollback | mine |
| `cmd+plus` | bigger text, in every window until kitty quits | default |
| `cmd+minus` | smaller text, likewise | default |
| `cmd+w` | close this tmux window, after asking y/n (the same as `prefix &`) | mine |
| `ctrl+shift+t` | a new tmux window, like `cmd+t` (kitty's own new-tab key, turned into tmux's) | mine |
| `cmd+enter` | split right, in tmux (the same as `prefix \|`; kitty's own split, turned into tmux's) | mine |
| `ctrl+shift+enter` | split right, in tmux, like `cmd+enter` | mine |
| `ctrl+shift+w` | close this tmux window, after asking, like `cmd+w` | mine |
| `ctrl+cmd+,` | reload kitty.conf | default |
| `Shift+drag` | select text with kitty itself, past tmux | default |

## tmux

| Keys | Does | Kind |
|---|---|---|
| `prefix \|` | split right, in the same folder | mine |
| `prefix -` | split down, in the same folder | mine |
| `prefix c` | a new window, in the same folder | mine |
| `prefix z` | zoom the pane: fill the window, and back | default |
| `prefix q` | show each pane's number for a moment; press a number to go to that pane | default |
| `Alt+←` | go to the pane on the left | mine |
| `Alt+→` | go to the pane on the right | mine |
| `Alt+↑` | go to the pane above | mine |
| `Alt+↓` | go to the pane below | mine |
| `Alt+Shift+←` | move the pane's border left (hold to keep going) | mine |
| `Alt+Shift+→` | move the pane's border right | mine |
| `Alt+Shift+↑` | move the pane's border up | mine |
| `Alt+Shift+↓` | move the pane's border down | mine |
| `prefix Space` | the next window | mine |
| `prefix Backspace` | the previous window | mine |
| `prefix n` | the next window | default |
| `prefix p` | the previous window | default |
| `prefix w` | pick a window from a list | default |
| `prefix s` | pick a session: each row shows its ID (`$N`) and description; `→` opens its windows (`@N`) and panes (`%N`); `x` kills the highlighted one (not your own: use `prefix X`), `t` tags, `X` kills the tagged | mine |
| `prefix D` | describe this session in a few words (shown in `prefix s` and `prefix y`; empty clears it) | mine |
| `prefix y` | copy a pane's ID (`%N`), for a skill that watches a pane: type to filter, Enter copies | mine |
| `prefix j` | jump to the next window with a 🔴 (a Claude waiting on you), in any session; the flag comes off as you arrive | mine |
| `prefix $` | rename this session | default |
| `prefix X` | close this session, after asking | mine |
| `prefix A` | keep the Mac and its screen awake for 12 hours, or stop if it's on (the shell's `awake`) | mine |
| `prefix d` | leave tmux, closing the kitty window; the session keeps running in the background, unless it was the last kitty window | default |
| `prefix [` | scroll back with the arrow keys (`q` leaves) | default |
| `prefix r` | reload tmux.conf | mine |
| `prefix Ctrl+Space` | send a real Ctrl+Space to the program in the pane | mine |
| `prefix ?` | this cheat sheet, in a popup (`q` closes it) | mine |
| `prefix I` | install plugins added to tmux.conf (tpm) | mine |
| `prefix U` | update the plugins (tpm) | mine |
| `prefix Alt+u` | remove plugins taken out of tmux.conf (tpm) | mine |
| `prefix Ctrl+s` | save the sessions now (resurrect; continuum also saves every 15 minutes) | mine |
| `prefix Ctrl+r` | bring the saved sessions back (resurrect): quitting kitty saves them, then ends every session, and a new tmux starts empty | mine |
| `drag` | select text: it's copied to the clipboard and stays highlighted | mine |
| `click` | on a highlighted pane: clear the highlight and go back to live output | mine |
| `double-click` | copy a word | mine |
| `triple-click` | copy a line | mine |
| `right-click` | the pane menu: tmux's own items, then split, new window, next window, switch session, cheat sheet, reload and every tmux key, each with its key; in a Claude pane too (left-clicks and scrolling still go to Claude); in yazi, yazi's own menu | mine |
| `wheel` | scroll the pane's history | default |

A 🔴 in front of a window's name means the Claude in it is waiting for you: it asked for
permission, or finished its turn while you were elsewhere. The status bar also shows 🔴 and the
names of the sessions that have one, before the time. Going to the window (`prefix 2`, a click,
`prefix s`), or typing to that Claude, takes it off.

## shell

| Keys | Does | Kind |
|---|---|---|
| `keys <words>` | search this cheat sheet (fzf), starting with your words: `keys split down` | mine |
| `Ctrl+r` | search your command history (fzf); Enter puts the command on the prompt | mine |
| `Ctrl+t` | find a file below this folder and type its path (fzf) | mine |
| `Alt+c` | find a folder below this one and go into it (fzf) | mine |
| `z dot` | jump to the folder you use most whose path matches "dot" (zoxide) | mine |
| `zi` | pick a folder you've used from a list (zoxide) | mine |
| `claude` | resume this folder's last conversation; `claude --new` starts a new one | mine |
| `clear` | clear the screen and the scrollback | mine |
| `awake` | keep the Mac and its screen awake for 12 hours (the browser keeps running); `awake off` stops, `awake status` asks. Same as tmux `prefix A` | mine |
| `mise run usage` | a report of what you've run this week: what you use, what you never touch, and suggestions (`--days 30` for longer; `--review` opens a Claude to pick an improvement and build it) | mine |
| `Ctrl+a` | go to the start of the line | default |
| `Ctrl+e` | go to the end of the line | default |
| `Ctrl+u` | delete the whole line | default |
| `Ctrl+l` | clear the screen | default |
| `Ctrl+c` | stop the running command | default |

## Branch sessions

A branch session is a branch folder (a git worktree in `<repo>/.claude/worktrees/`) with its own
tmux session: Claude on the left and yazi on the right in window 1, a shell in window 2. In a
branch folder, use git, not jj. Run these inside a repo.

| Keys | Does | Kind |
|---|---|---|
| `wt new <branch>` | a new branch folder (`phil-<branch>`) and its session; switches to it. In a jj repo it's a jj workspace off `trunk()`: push with `jj git push --named phil-<branch>=@` | mine |
| `wt open [name]` | go to a branch folder's session, starting it if needed, and bring back Claude (left) and yazi (right) if they're gone (in a fresh `work` window; nothing else is touched). No name: the branch you're in; otherwise fzf picks if the name isn't exact | mine |
| `wt ls` | the branch folders: whether each session runs, whether files changed | mine |
| `wt close [name]` | remove a branch folder and end its session (asks first). jj: the folder goes to the Trash and its changes stay in `jj log` | mine |
| `wt prune` | remove the branch folders whose work has merged (shows them, asks first) | mine |
| `wt layout <name>` | this repo's sessions start `~/.config/tmuxinator/<name>.yml` | mine |
| `claude -w <name> --tmux` | a quick one-off: Claude in a new worktree, in its own tmux session | default |

## yazi

The file browser: run `yazi` in a folder. Markdown files preview rendered (glow).

| Keys | Does | Kind |
|---|---|---|
| `Enter` | open: a folder goes in; a text file opens in micro in a new pane below yazi (`ctrl+q` closes it; outside tmux, micro opens here) | mine |
| `Shift+Enter` → micro here | open the text file in micro in yazi's own pane, the old way | mine |
| `O` | open the file in VS Code | mine |
| `Shift+Enter` | pick what to open the file with | default |
| `↑` `↓` or `k` `j` | the previous or next file | default |
| `←` `→` or `h` `l` | up to the parent folder, or into this one | default |
| `g g` / `G` | the top or bottom of the list | default |
| `Space` | select this file and move down | default |
| `y` / `x` / `p` | copy / cut the selected files; paste them here | default |
| `d` | move the selected files to the Trash | default |
| `a` | a new file (end the name with `/` for a folder) | default |
| `r` | rename | default |
| `/` | find a file by name in this folder | default |
| `f` | show only the files whose names match | default |
| `.` | show or hide hidden files | default |
| `Z` | jump to a folder you use often (zoxide) | default |
| `z` | find a file or folder below this one (fzf) | default |
| `c c` | copy this file's path | default |
| `g h` | go home | default |
| `Esc` | clear the selection or the search | default |
| `right-click` | a menu of what yazi can do with the file you clicked: open, VS Code, new file or folder, rename, copy, cut, paste, copy path, Trash, find, hidden files; each item shows its key | mine |
| `~` | all the keys | default |
| `q` | quit yazi | default |

## micro

The editor: `micro <file>`, and what git, jj and yazi open. Its keys are the usual ones. Long
lines wrap at word boundaries on screen (`softwrap` and `wordwrap` in its settings.json;
`ctrl+e`, then `set softwrap off`, turns it off for a while).

| Keys | Does | Kind |
|---|---|---|
| `ctrl+s` | save | default |
| `ctrl+q` | quit (it asks if there are unsaved changes) | default |
| `ctrl+c` / `ctrl+x` / `ctrl+v` | copy / cut / paste; with nothing selected, copy or cut the line | default |
| `ctrl+z` / `ctrl+y` | undo / redo | default |
| `ctrl+f` | find; `ctrl+n` and `ctrl+p` the next and previous match | default |
| `ctrl+a` | select everything | default |
| `ctrl+l` | go to a line number | default |
| `ctrl+d` | duplicate the line | default |
| `ctrl+k` | cut the line | default |
| `Shift+arrows` | select | default |
| `click` / `drag` / `wheel` | place the cursor / select / scroll | default |
| `ctrl+e` | the command bar: `set colorscheme ` then Tab lists them | default |
| `ctrl+g` | help: every key | default |

In tmux, micro doesn't get `Alt+arrows` (word left and right, move a line up or down): tmux takes
them for its panes (kept in the lab, D4). `ctrl+←` and `ctrl+→` still move by word.

## Claude

| Keys | Does | Kind |
|---|---|---|
| `shift+enter` | a new line in the prompt (kitty and VS Code send it) | mine |
| `Esc` | stop Claude mid-answer | default |
| `Esc Esc` | go back to an earlier message | default |
| `Shift+Tab` | switch mode (normal, accept edits, plan) | default |

## VS Code

| Keys | Does | Kind |
|---|---|---|
| `Ctrl+Space` then `\|` | split the editor right, the same as tmux | mine |
| `Ctrl+Space` then `-` | split the editor down, the same as tmux | mine |
| `Ctrl+Space Ctrl+Space` | the suggestions list (a single Ctrl+Space now starts a split key) | mine |
| `cmd+k …` | VS Code's own two-step keys, free again | default |
| `shift+enter` | in the terminal: a new line in Claude's prompt | mine |
| `cmd+p` | open a file by name | default |
| `cmd+shift+p` | run any command by name | default |
| `cmd+j` | show or hide the terminal panel | default |
