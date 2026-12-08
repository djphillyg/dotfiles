# `wt open` brings the layout back

Approved by Phil 2026-12-08: "when i go into a session and say wt open it should open the
claude session on left and yazi on right".

## Why

`wt open` built the layout only when the branch's session didn't exist. After yazi was quit (its
pane closes) or the Claude pane was reused, `wt open` switched to what was left: "just the
directory".

## Approaches

- **Add a fresh `work` window when the layout is gone (picked):** predictable, and it can't
  disturb what the session already holds (a Claude from another folder, a shell mid-task).
- **Repair the current window in place:** rejected; that window can hold other things, and
  adding panes beside them mixes work.

## Design

- `wt open` with no name: the branch whose folder holds the current folder, else the branch
  whose session this is (inside tmux), else the picker as today. The main checkout doesn't count.
- When the session exists and the repo uses the default layout: look for a window with a Claude
  pane (pane command `claude`, or Claude's version number like `2.1.339`) and a yazi pane (`yazi`,
  or `micro` opened from it), both in the branch folder. Found: switch to it. Not found: add a
  window `work` in the branch folder, Claude on the left (the `claude` function, so it resumes
  the folder's conversation), yazi on the right, `main-vertical` like default.yml, Claude
  selected; switch to it. Nothing existing is closed, moved or resized.
- A repo with its own layout (`wt layout`): switch as today.
- KEYS.md's `wt open` row says it; LEARNING.md `- new:`.

## Checks

A throwaway tmux server, a scratch git repo with a branch folder: session missing → layout;
yazi pane killed → `wt open` adds `work`; layout intact → no new window; no-name from inside the
branch folder picks it. Then `keys:check`, doctor.
