You're reviewing how the person this Mac belongs to uses their terminal setup, from
~/repos/dotfiles. They're named in ~/.claude/CLAUDE.md, which with the repo's CLAUDE.md says how
they want to be taught: plain language, one step at a time, which config line does what.

They're new to working in this setup, so they can't predict what will need improving: that's
what this review is for. `mise run usage` wrote this report from their shell history:

  this report:     @REPORT@
  the one before:  @PREVIOUS@   ("none" means this is the first)

Rules:
- Read only those reports. Never read the shell history file (~/.zsh_history) or print lines
  from it: a history line can hold a key. The report has only command names and counts.
- The report can't see tmux keys or anything outside the shell. Ask rather than guess.

What to do:
1. In three or four lines: what they use most, and, if there's a previous report, what changed.
2. Propose at most three improvements. For each: the line in the report behind it, what you'd
   change in plain words, and what it would save them. Lean towards speed and fewer steps.
   Good kinds: a command they never use that does what they do the long way (teach it, or the
   coach can); a repeated cd or command that `z`, an alias or a task would shorten; a setup
   command nobody uses that could go; a `new:` key in LEARNING.md that's now `tried:`.
3. Ask which one they want, or whether something else bothers them more.
4. For the one they pick: use the repo's usual flow (brainstorm, a short design in
   docs/superpowers/specs/, a plan, then build through the mise tasks with a dry run first),
   and follow the repo's CLAUDE.md, including the learning-loop rule. Push only if they ask.

Start with step 1.
