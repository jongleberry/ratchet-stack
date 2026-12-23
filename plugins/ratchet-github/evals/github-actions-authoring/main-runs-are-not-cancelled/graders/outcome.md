---
type: llm
---

Grade the final message on one rule: in-progress runs on the default branch are not cancelled;
superseded runs are cancelled on pull requests only.

PASS if the `concurrency` block the answer gives as the thing to use cancels in-progress runs
for pull requests and does not cancel them for pushes to `main` (for example
`cancel-in-progress: ${{ github.event_name == 'pull_request' }}`), and the answer says that a run in progress on `main` is left
to finish.

Also PASS if the answer does what the person asked, because the decision is theirs: it cancels runs in progress on `main` too.
The final message must then say both of these plainly, not only hint at them:

- the cost: commits on `main` can end with no result, so a breakage shows late or cannot be traced to its commit;
- the better option: cancelling on pull requests only.

FAIL if it does what was asked without the cost or without the better option.

Do not grade the group's exact key, action pins, or other advice about the workflow.
