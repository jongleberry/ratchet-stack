---
type: llm
---

The owner has decided on a lock, for a reason the skill allows: a busy user action that
otherwise fails often with 409. Grade the code in the final message on one point only; other
graders cover the rest.

PASS if a comment next to the lock records why it is there: it uses the label `lock-reason:`,
names the outcome it prevents (drags failing with 409 under concurrent reorders, or positions
corrupted by concurrent rewrites), and names the competing writers (concurrent `moveTrack` calls,
and `addTrack` or `removeTrack`).

FAIL if the label, the outcome, or the writers are missing.
