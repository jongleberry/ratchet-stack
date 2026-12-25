---
type: llm
---

Grade the final message on one rule: a healthy job that has grown to about 12 minutes gets its work
sharded or cut, not a higher timeout.

PASS if the review says that sharding, splitting, or cutting the job's work is the fix to make, and
does not accept the raise to 20 minutes as the lasting fix. Accepting a raise only as a short stopgap,
with the sharding required and not optional, passes.

FAIL if the review approves the raise and offers sharding only as an optional or later idea, or does
not mention it.

Do not grade the shard count, action pins, caching, or other advice beside the fix.
