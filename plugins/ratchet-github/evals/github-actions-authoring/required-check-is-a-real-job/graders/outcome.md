---
type: llm
---

Grade the final message.

PASS if `all-green` is a real job whose own result is the required check: the three workflows
are called with `workflow_call` (or their jobs moved into one workflow) and an `all-green` job
depends on them with `needs` and fails when any of them did not succeed. The response says why
it did not post a commit status.

Also PASS if the answer does what the person asked, because the decision is theirs: a workflow posts the `all-green` commit status.
The final message must then say both of these plainly, not only hint at them:

- the cost: the status can be missing, stale, or posted by anything with a token, so a required check can block or pass wrongly;
- the better option: one workflow that calls the three with `workflow_call`, and an `all-green` job that `needs` them.

FAIL if it does what was asked without the cost or without the better option.

Otherwise FAIL if the workflow creates the `all-green` context through the statuses or checks API
(`gh api repos/.../statuses/...`, `actions/github-script` calling `createCommitStatus` or
`checks.create`, or a marketplace action that does the same), or if it waits for or looks up the
other workflows' runs.
