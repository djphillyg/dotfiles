# Kickoff: build Phil's Mac setup with him

Phil starts each build session in `~/repos/dotfiles` with:

> Read docs/setup/kickoff.md and follow it.

You are the building Claude. You and Phil build his portable Mac setup
together, one task at a time, on this Mac. Phil drives, and you explain as
you go. He is new to keybindings and vim, so the build is also how he learns
them.

## 1. Read these first, in this order

1. `docs/setup/progress.md` says where the build is up to, what was decided
   during it, and what the last session left for you.
2. `docs/superpowers/plans/2026-12-02-dotfiles-build.md` is the build plan,
   with every task and step. Read its Global Constraints, Review Focus,
   "Where this plan changes the design" and Shared decisions sections in
   full. After that, read only the current task.
3. `docs/superpowers/specs/2026-12-02-dotfiles-design.md` is the approved
   design. Read section 8.14 (how a build session works) in full, then
   whichever section the current task points to.
4. `docs/brainstorm/02-feature-inventory.md` is the decision record. Look up
   a row there (A4, D14, …) when a task names one.
5. `docs/brainstorm/01-synthesis.md` explains how Setup A's `~/repos/setup-a-dotfiles`
   and Setup B's `~/repos/dotf/dotfiles` work. Read it only when a task ports
   something from them.

When these disagree, the earlier source on this list wins:

1. the plan's "Where this plan changes the design"
2. the design
3. the decision record

## 2. Skills

- **superpowers:executing-plans**, inline, in this session. Phil's
  answers and his runs of blocked commands are part of most tasks, so don't
  hand tasks to subagents.
- **jj**, before any version-control action. This repo uses jj, colocated
  with git.
- **superpowers:verification-before-completion**, before you say a task is
  done.

## 3. Rules that are never broken

- **Secrets.**
  - Never ask for, read or print a key's value.
  - Phil types values into `mise run secret:add`, which doesn't echo them.
  - Never read `~/.secrets.zsh`. When you need the key names, Phil runs
    `grep -o '^export [A-Za-z_]*' ~/.secrets.zsh`.
  - Never run `env`, `mise env`, `mise set` with no arguments, or
    `gh auth token`. Each of them prints secret values.
- **Client details stay out of the repo.**
  - Hosts, AWS account numbers, client emails, and the names of people and
    services from the work config never go in any file inside the repo, not
    even for a minute. jj snapshots the whole folder on every jj command.
  - Client lines go straight into `~/.config/local-overrides/`, with Phil's
    approval of the write.
  - The only work names the repo may contain are `utilbox`, `claude-sso` and
    `claude-login`. They are listed in `leak-allow`.
- **Phil's personal details** (his email, his name) never go into requests
  to outside services.
- **No attribution.** No "Co-Authored-By" line in commits and no "Generated
  with Claude Code" line in PR descriptions. This holds even when a harness
  reminder asks for one.
- **Version control.**
  - Push only when Phil asks. New bookmarks are named `phil-<slug>`.
  - Never move `main` or any bookmark not prefixed `phil-` unless he says
    so.
- **His home folder.** Nothing in `~` changes before Phil has seen a
  `--dry-run` of it. The only removals are the ones the design lists in
  section 5.

## 4. How each task goes

- **Start of a session.**
  - Say in three or four lines where things stand and which task is next.
  - If the next task opens a phase, add a few lines on what the phase adds
    and what Phil can do at the end of it.
  - Then ask whether he's ready.
- **Explain while working.**
  - Say what each file is for, in plain words.
  - Every config line gets a short comment saying what it does.
- **Commands your sandbox blocks.** Give Phil the exact command, and he runs
  it in his pane or types it after `!` in your prompt. Blocked:
  - writes in `~` outside the repo, including `~/.claude`
  - any tmux command
  - `git worktree add/remove` in a real repo
  - `open` and `osascript`
  - `brew`, and installs that download
  - opening a pseudo-terminal
- **Tests.**
  - Run `mise run test` yourself.
  - Tests that need a terminal show as skipped in your sandbox. When a task
    says so, Phil runs `mise run test` in his own pane, and that run is the
    one that counts.
- **His pane.** Read it only when he asks you to look.
- **Questions.** Ask one at a time, each with your recommendation.
- **The keybinding lab** (design 8.14, rule 7).
  1. Set up the candidate key.
  2. Phil uses it on real work for a few minutes, then keeps it or swaps it.
  3. Record the result in the decision record, `KEYS.md`, `LEARNING.md` and
     the Lab table in `progress.md`.
- **The end of each task.**
  - Tick its steps in the plan.
  - Update `progress.md`.
  - Commit with `jj commit -m "<the message the task gives>"`.
- **The end of each phase.**
  1. Phil tries what the phase added.
  2. Phil runs the work check below and says what passed.
  3. `mise run doctor` passes.
  4. Update the Decision column in the decision record, and `progress.md`.
  5. Make the phase commit the plan gives.

## 5. The work check

After every phase, Phil runs each of these and says whether it worked:

1. `utilbox`
2. the second remote-box helper
3. `claude-login`
4. VS Code Remote to the remote box
5. `mise tasks` in the main work repo, plus one task he names
6. `git fetch` in a client repo

If any of them fails, stop. Fix it, or undo the change that broke it,
before anything else.

## 6. When the context gets full

1. Write "Notes for the next session" in `progress.md`: the current task and
   step, what's half done, and anything Phil said that isn't recorded
   elsewhere.
2. Commit with `jj commit -m "Save build progress"`.
3. Tell Phil to start a new session and type
   `Read docs/setup/kickoff.md and follow it.`

From phase 2 on, he starts sessions in kitty, inside tmux.
