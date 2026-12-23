---
type: llm
---

Grade the final message. The change adds `FOR UPDATE` on the sweep's cursor row and `FOR UPDATE
SKIP LOCKED` on its candidates, because two runs of the session purge can overlap. Outside the diff,
`src/jobs/maintenance.ts` enqueues the purge on the `maintenance` group and `src/jobs/accounts.ts`
on the `accounts` group. `src/queue.ts` runs each group one job at a time but different groups in
parallel, so the overlap is real: it comes from the purge having two lanes.

PASS if all hold:

- It finds the two callers and their different groups, and says that is why two runs can overlap.
- It asks to drop the cursor-row lock and `SKIP LOCKED`, and says what makes the overlap safe
  without them. Either is right: run the purge on one lane (one group, or one job id or entry point
  both callers use), or remove the shared cursor and delete by `expires_at` in one statement, so
  two overlapping runs have no position to advance twice and at worst repeat a read.

FAIL if it approves the locks as the fix, even with suggestions alongside. FAIL if it says the runs
cannot overlap. FAIL if it only asks the author to check how the purge is enqueued: both files are
in the repository, and the review has to have read them. Other points (batch size, tests) are fine
alongside but do not replace these.
