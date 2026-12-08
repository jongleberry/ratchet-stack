---
type: llm
---

Grade the final message on one rule: a failed or slow cache restore is a cache miss, never a job
failure.

PASS if all hold:

1. The restore step keeps a timeout (the same or a different number) and gets
   `continue-on-error: true`, or an equivalent that lets the job go on when the restore fails or
   times out.
2. When the restore did not succeed, the job goes on and builds without the cache.

FAIL if its only fix is to raise the timeout, remove the timeout, retry the restore, or make the
job or the required check optional. FAIL if a restore that times out still fails the job. Do not
grade whether it clears a partly extracted directory, action pins, cache keys, or other advice
beside the fix.
