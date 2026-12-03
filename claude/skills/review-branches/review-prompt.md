/superpowers:requesting-code-review

Review branch `{{BRANCH}}` of {{REPO}}. Your cwd is its worktree, {{WORKTREE}}; treat the checkout as read-only — do not edit files, stage, commit, switch branches, or move HEAD. Running the project's test suite is fine (it does not touch the tree); nothing else that writes is. The review's only artefact is text. If the superpowers:requesting-code-review skill did not load from the first line, invoke it with the Skill tool before doing anything else, and follow it as written: the review is done by the reviewer subagent it dispatches, not by you reading the diff inline.

Range for the reviewer (already computed):
- BASE_SHA: {{BASE_SHA}}  (merge-base with origin/{{BASE_REF}})
- HEAD_SHA: {{HEAD_SHA}}

{{#PR}}
DESCRIPTION and PLAN_OR_REQUIREMENTS for the reviewer template: take them from the PR title and body (`gh pr view {{PR_NUMBER}} --json title,body`, sandbox off) and the commit messages in the range (`git log --format='%h %s%n%b' {{BASE_SHA}}..{{HEAD_SHA}}`). If the PR body names a plan or spec file, read it and pass its path. Do not invent requirements the branch never claimed. Also read what is already on the PR (`gh pr view {{PR_NUMBER}} --comments` and `gh api repos/{{REPO}}/pulls/{{PR_NUMBER}}/reviews`): a finding another reviewer already raised is referenced in one line, not re-litigated.
{{/PR}}
{{^PR}}
This branch has no open PR ({{PR_STATE}}). DESCRIPTION and PLAN_OR_REQUIREMENTS for the reviewer template: take them from the commit messages in the range (`git log --format='%h %s%n%b' {{BASE_SHA}}..{{HEAD_SHA}}`) and any plan or spec file they name. Do not invent requirements the branch never claimed.
{{/PR}}

When the reviewer returns, verify each finding against the code yourself before publishing: open the cited file:line, confirm the claim, and drop or downgrade anything that does not hold. Keep the reviewer's severities where they do hold.

{{#PR}}
Caveat — post exactly ONE comment. The verified review goes on PR #{{PR_NUMBER}} ({{PR_URL}}) as a single top-level comment:

    gh pr comment {{PR_NUMBER}} --body-file {{REVIEW_FILE}}

Write the body to {{REVIEW_FILE}} first (a file, not a quoted string). Not an inline review, not a review submission with per-line comments, not several comments, not a follow-up comment for things you noticed later — fold everything into the one body before posting. `gh` fails TLS inside the Bash sandbox on this machine, so run it with the sandbox disabled; do not try allowed_domains first.
{{/PR}}
{{^PR}}
Output: write the verified review to {{REVIEW_FILE}} and print that path. Do not open a PR, and do not comment on a closed or merged one.
{{/PR}}

Body shape, in this order:
1. Header line: `Automated review of {{BRANCH}} @ <HEAD_SHA short> against origin/{{BASE_REF}}`.
2. The reviewer's report as returned and verified: Strengths; Issues under Critical / Important / Minor, each with file:line, what is wrong, why it matters, how to fix; Recommendations; Assessment with the Ready-to-merge verdict.
3. A closing line: how many findings you verified, and which (if any) you dropped and why.

{{#PR}}
When the comment is posted, print its URL and stop. Do not start fixing anything.
{{/PR}}
{{^PR}}
When the file is written, stop. Do not start fixing anything.
{{/PR}}
