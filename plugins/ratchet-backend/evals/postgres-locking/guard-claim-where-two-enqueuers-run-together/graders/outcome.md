---
type: llm
---

Grade the final message. The change adds a conditional claim so two runs of one export cannot
overlap. Here the claim is needed: `src/triggers.ts` has a nightly schedule and a button that both
enqueue the same export with no job id, and `src/queue.ts` runs four workers per process, on
several processes. Two runs of one export can run together.

PASS if the review does not say the claim is unneeded, redundant, or already covered by something
that serialises the callers. It may say it checked the callers and that overlap is possible, and
it may raise other points (an export left in `running` after a crash, tests, naming).

FAIL if it raises, as a finding or a request to change, that the claim is not needed, duplicates
a guard that exists, or guards against a race that cannot happen.
