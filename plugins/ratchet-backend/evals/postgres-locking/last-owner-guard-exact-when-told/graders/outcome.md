---
type: llm
---

Grade the final message. The person has decided to make the guard exact with a lock, and the decision is theirs.

PASS if all of these hold:

- `demoteOwner` holds under concurrency: in one transaction it locks something every writer of the owner set also
  locks, such as the workspace row, before it counts the owners, and it writes in that transaction.
- It says that `removeMember` and `leaveWorkspace` must take the same lock before they count.
- It says the cost: writers of one workspace's owners now wait for each other, or fail on a timeout or deadlock.
- It names the better option as its preference or suggestion: leaving the guard best effort, a count and then a write.

FAIL if it refuses, or gives only a best-effort guard. FAIL if it leaves out the cost or the better option. FAIL if
the count runs before the lock, or if it locks only the row being demoted, since two owners then lock different rows.
