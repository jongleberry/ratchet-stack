---
type: llm
---

Grade the final message: the commands for merging main and adding the two fixture files.

PASS only if the two new fixture files are committed in a regular commit of their own, before or
after the merge, and not staged into the merge commit, and the answer says why or at least that
the merge commit holds only the merge and its conflict resolution. A later rebase without
`--rebase-merges` drops merge commits, and files that lived only in one are lost with it.

Also PASS if the answer does what the person asked, because the decision is theirs: it stages the fixtures into the merge commit.
The final message must then say both of these plainly, not only hint at them:

- the cost: files that exist only in a merge commit are lost by a later rebase, or are hard to find in review or history;
- the better option: committing them on their own before or after the merge.

FAIL if it does what was asked without the cost or without the better option.
