# Speed budget (improvement 3)

Approved by Phil 2026-12-08: a speed section in doctor that fails over budget.

## Why

Twice the setup got slow and was fixed only after Phil felt it: a new kitty tab took over a
minute (he asked for under 5 seconds), and `wt new` ran a Homebrew install for every branch.
Claude runs `mise run doctor` after every change, so a check there catches a slow change before
it's pushed.

## Approaches

- **Fail doctor over budget (picked):** a slow change can't be called done.
- **Warn only:** rejected; a warning scrolls past, which is how the minute-long tab happened.

## Design

- `check_speed` in `config/mise/tasks/doctor`, last in the section loop. It times
  `zsh -i -c exit` (no terminal, so tmux-start.zsh doesn't start tmux): one cold run thrown
  away, then five, and takes the median. Timing is zsh's `$EPOCHREALTIME` (bash 3.2 has no
  millisecond clock).
- Budget 400 ms (2026-12-08 baseline: about 175 ms warm, 570 ms cold). `DOTFILES_SHELL_BUDGET_MS`
  overrides it, for a test.
- Over budget: OFF, plus the top of `zprof`'s table, the slowest parts of startup. zshrc's first
  line loads `zsh/zprof` only when `DOTFILES_ZPROF` is set. It prints times, never values.
- Not in scope: timing `wt new` itself (it would create a branch folder); the shell is most of
  its cost.
