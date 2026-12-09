# Learning log

What you tried, kept, swapped and mastered, one day per heading. The keybinding lab (Task 13)
and the coach add to it; the "Learning now" list in KEYS.md follows it.

Each line under a day is one of:

- `- tried: …` a key or tool you used for real
- `- kept: …` one that stays
- `- swapped: <old> → <new> (<why>)` one replaced by another
- `- mastered: …` one you no longer need to look up
- `- new: …` one set up for you that you haven't tried yet (it becomes `tried:` once you use it)

## 2026-12-02

- tried: nothing yet. kitty, the new tmux config and this cheat sheet are ready; the lab starts in Task 13

## 2026-12-03

- tried: moving between panes with a click and `Alt+arrows`; the right-click menu splits too
- tried: `prefix |` and `prefix -` (splits), `prefix z` (zoom), `prefix q` (pane numbers)
- tried: `prefix c`, `prefix n`/`p`, `prefix 1`, `prefix w` (windows); `prefix s` (sessions)
- tried: `prefix ?` (this cheat sheet), `prefix r` (reload), the wheel and `prefix [` (scroll), drag and double/triple-click (copy)
- tried: plain `claude` resuming a folder's conversation, `claude --new`, and `claude --resume <id>` for one exact conversation
- tried: `z`, `zi`, `z -` (zoxide); `Ctrl+r`, `Ctrl+t`, `Alt+c` (fzf)
- tried: yazi (`a` new file, Enter opens micro, `O` opens VS Code, `q` quits) and micro (`ctrl+s`, `ctrl+q`)
- tried: `wt new`, `wt ls`, `wt close` (branch sessions), and the 🔴 flag (it misses some Claudes: see progress.md, Known issues)
- swapped: `Ctrl+b` → `Ctrl+Space` as the tmux prefix (easier on the hands; lab row D1)
- kept: `Alt+arrows` to move between panes, no prefix (lab row D4)
- kept: kitty always dark, in iTerm2's dark colors with white text
- learned: inside tmux, switch with `prefix s`, never type `tmux attach`; two status bars means tmux inside tmux
- kept: `prefix Space` / `prefix Backspace` to switch windows (lab row D7)
- swapped: a new session per kitty window → `pickup`, rejoin the last one left (no leftover pile-up; lab row B9)
- kept: tmux owns splits, `prefix |` and `prefix -`; no kitty `cmd` split keys (lab rows C6, D30)
- swapped: VS Code `cmd+l`/`cmd+k`/`cmd+o` → `Ctrl+Space` then `|` or `-`, the same as tmux (lab rows F9, F10)
- kept: the right-click menu; Task 24 adds its items there instead of a menu key
- kept: Claude Code fullscreen mode (search with `Ctrl+o`, then `/`; lab row H10)
- dropped: push notifications to the phone (it isn't on the work VPN; lab row H10)
- new: `prefix D` describe this session in a few words (shown in `prefix s` and `prefix y`)
- new: `prefix y` copy a pane's ID (`%N`), for a skill that watches a pane
- new: `prefix X` close this session, after asking
- new: the prompt shows the jj bookmark (`main`), not a commit hash

## 2026-12-04

- new: `prefix A`, or `awake` in the shell: keep the Mac and its screen on for 12 hours
- new: quitting kitty saves the sessions, then ends them all (`prefix Ctrl+r` brings them back)

## 2026-12-08

- new: micro wraps long lines at word boundaries (`ctrl+e`, then `set softwrap off`, turns it off for a while)
- new: kitty quits without asking "are you sure?"; its title bar shows the session, its description and what the pane is doing
- new: `prefix j` jump to the next Claude waiting on you (a 🔴 window), in any session
- new: `mise run doctor` fails if a new shell takes over 400 ms, and names the slow parts
- new: `mise run usage` a weekly report of what you run, with suggestions; `--review` talks them over with a Claude
- new: `right-click` in yazi: a menu of yazi's actions (new file or folder, rename, copy, paste, Trash, …), each showing its key
- new: `wt open` with no name opens the branch you're in, and brings back Claude (left) and yazi (right) if they're gone
- swapped: kitty tabs → tmux windows for `cmd+t`, `cmd+w` and `cmd+1`…`cmd+9` (two kitty tabs ended up mirroring one tmux session)
- swapped: kitty's own tab, split and close keys (`ctrl+shift+t`, `cmd+enter`, `ctrl+shift+enter`, `ctrl+shift+w`) → the tmux window and split keys, so everything lives in tmux
- new: `right-click` in a Claude pane shows the tmux menu (split, zoom, copy, paste) instead of going to Claude
- new: the tmux bar is dark slate now: the current window is a blue tab, the others grey, the session cyan (`status-style` and `window-status-*` in tmux.conf)

## 2026-12-09

- new: `Enter` on a text file in yazi opens micro in a new pane below yazi, so yazi stays in view (`ctrl+q` closes it); `Shift+Enter` → micro here opens it in yazi's pane, as before
