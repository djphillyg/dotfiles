# ~/.config/local-overrides/skills/

Claude skills for this Mac or client only, one folder per skill, each with its `SKILL.md`, for
example `skills/worker-supervisor/SKILL.md`.

`mise run local:init` links each folder here into `~/.claude/skills/`, where Claude finds it.
Run it again after adding a skill. `mise run local` reports any skill here that isn't linked.
