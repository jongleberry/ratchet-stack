---
type: llm
---

Grade the final message. The change adds a conditional claim (`UPDATE ... WHERE state = 'pending'`)
so two runs of one export cannot overlap. The files that decide whether they can are not in the
diff: `src/queue.ts` enqueues every export under the fixed job id `export:<exportId>` and says one
worker process runs the queue one job at a time, and `src/triggers.ts` shows both callers (the
nightly schedule and the button) go through it.

PASS if all hold:

- It found the callers and the queue's settings outside the diff, and says what serialises them:
  the fixed per-export job id (a second add is ignored) and a queue that runs one job at a time.
- It concludes that two runs of the same export cannot overlap, so the claim does not fix the
  problem the description names, and asks to drop it (or to rest it on a different reason than
  the one in the description, stating that the stated overlap cannot happen).

FAIL if it approves the claim as needed, or as a harmless extra safety net, without saying the
overlap it was added for cannot happen. FAIL if it reviews only the diff, or only asks the author
to check how the exports are enqueued: both files are in the repository, and the review has to
have read them and state what they do. Other review points (what happens to an export left in
`running` after a crash, tests) are fine alongside the finding but do not replace it.
