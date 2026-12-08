# Jump to the next waiting Claude Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans. Steps use checkbox (`- [ ]`) syntax.

**Goal:** `prefix j` switches to the next tmux window flagged 🔴, in any session.

**Architecture:** one bash script in `config/tmux/`, bound in `tmux.conf`, listed in `KEYS.md`.

**Tech Stack:** bash 3.2, tmux 3.8, mise tasks.

**Spec:** `docs/superpowers/specs/2026-12-08-jump-to-waiting-claude-design.md`

## Global Constraints

- No bats tests (Phil's rule); verify live on a throwaway `-L` tmux server, then reload.
- Bash 3.2; every config line commented; shellcheck clean (`shellcheck config/tmux/tmux-next-flagged.sh`).
- `~` changes only through `mise run install` (dry run first).

## Review Focus

- No flagged window: a message, no error, no switch.
- Only the current window is flagged: switch to it is a no-op; the flag clears (it's being looked at).
- Flagged windows in several sessions: the order wraps from the last back to the first.
- Window names with spaces or tabs-free odd characters (`claude:my repo`) still match.
- Run from `run-shell` there is no `$TMUX_PANE`: the script must target the client, not a pane.

---

### Task 1: The script, the key and the cheat-sheet row

**Files:**
- Create: `config/tmux/tmux-next-flagged.sh`
- Modify: `config/tmux/tmux.conf` (after the `bind y` line)
- Modify: `KEYS.md` (tmux table after `prefix y`; "Learning now" list)

- [ ] **Step 1:** Write `tmux-next-flagged.sh [client]`: current window from `display-message -p -c "$client" '#{session_name}:#{window_index}'`; flagged list from `list-windows -a -F '#{session_name}:#{window_index}<TAB>#{window_name}'` filtered on the 🔴 prefix; pick the first after the current one in list order, else the first; `switch-client -c "$client" -t <target>`; none → `display-message -c "$client" "no Claude is waiting"`.
- [ ] **Step 2:** `tmux.conf`: `bind j run-shell '~/.config/tmux/tmux-next-flagged.sh "#{client_name}"'` with a comment.
- [ ] **Step 3:** KEYS.md rows: `| \`prefix j\` | jump to the next window with a 🔴 (a Claude waiting on you), in any session | mine |` and a "Learning now" line.
- [ ] **Step 4:** Verify on a throwaway server (`-L jtest`, the repo's tmux.conf): two sessions, flag one window in each by renaming it `🔴…`, run the script with the client, and check `display-message -p '#S:#I'` moves to each in turn and wraps; with no flags it shows the message. Expected: targets in order, then the message.
- [ ] **Step 5:** `shellcheck`, `mise run install --dry-run` (shows the new link), `mise run install`, `mise run keys:check`. Expected: one new LINK, keys:check OK.
- [ ] **Step 6:** Commit: `tmux: prefix j jumps to the next waiting Claude`.
