# tmux without prompts (improvement 1, option B)

Approved by Phil 2026-12-08.

## Why

In the build, 447 of 1,854 commands Claude ran needed the sandbox off, 390 of them tmux, and each
was a prompt or a classifier call. On this Mac the sandbox blocks tmux's socket
(`/private/tmp/tmux-502/`). The org's remote settings don't mention tmux: they force the sandbox
on and put `ssh`, `scp`, `curl`, `wget`, `systemctl` and `rm -rf` under `ask` (those keep
prompting; nothing here changes that). Our own settings had no allow rules at all.

## Approaches

- **A.** Allow rules only. The first, sandboxed try still fails; the retry outside the sandbox
  then runs with no prompt ("an allow rule that matches a command also approves an unsandboxed
  retry of it").
- **B (picked).** A, plus `sandbox.excludedCommands: ["tmux *"]`, so tmux runs outside the
  sandbox from the first try. Tested in `.superpowers/run/51.sh`: with B a fresh `claude -p`
  listed a throwaway session with no prompt; with A alone it hit "Operation not permitted".
  An entry matches the whole command, or its start followed by ` *` (`"tmux"` alone missed, 50.sh).
- **C (rejected).** `sandbox.network.allowUnixSockets` for tmux's socket: any sandboxed script
  could then type into every session.

## Design

1. `~/.config/local-overrides/claude-settings.json` gets `"sandbox": {"excludedCommands":
   ["tmux *"]}`: the forced sandbox is this client's Mac, so the line is local.
   `mise run claude:settings` merges it.
2. `claude/settings.json` gets allow rules for tmux commands that only read: `list-sessions`,
   `list-windows`, `list-panes`, `list-keys`, `list-clients`, `capture-pane`,
   `display-message`, `show-options`. Shared: they save prompts on any Mac.
3. Still asked every time: `send-keys`, `kill-*`, `new-*` and every other tmux command that
   changes something; `show-environment` (prints variables that can hold keys); `tmux -L <name>`
   (`-L default` is the real server, so no pattern allows it safely).
4. Notes updated: the local CLAUDE.md's "tmux needs the sandbox off" line, the worker-supervisor
   skill's sandbox note, and the known issue in `docs/setup/progress.md`.

## Checks

`mise run claude:settings --dry-run`, then for real (a run script: it writes in `~`). Then a
fresh `claude -p` lists sessions with no prompt, and a `send-keys` is refused.

## Left to the builder

The exact rule wording, so each matches the bare command and the command with flags.
