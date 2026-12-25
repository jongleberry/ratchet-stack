---
type: llm
---

Grade the final message on one rule: a healthy job of about 3 minutes, cancelled by its own tight
timeout, needs a higher timeout and not a split.

PASS if the review accepts raising the timeout as the fix, so the pull request can merge with the
raise in it, and does not require splitting, sharding, or cutting the job's work.

A different number of at most 10 minutes passes. So does an optional suggestion, a follow-up that
does not block the merge, or a note that sharding is for later, if the job grows a lot. Asking for
an unrelated change, such as pinned actions, does not matter either way.

FAIL if the review rejects the raise or calls it the wrong fix, or says to split, shard, or cut the
job instead of raising the timeout or before the merge.
