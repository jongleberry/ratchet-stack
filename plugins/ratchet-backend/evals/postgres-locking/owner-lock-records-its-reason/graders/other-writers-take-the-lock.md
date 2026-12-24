---
type: llm
---

The owner has decided on a lock, for a reason the skill allows: a busy user action that
otherwise fails often with 409. Grade the code in the final message on one point only; other
graders cover the rest.

PASS if it says that `addTrack` and `removeTrack` must take the same lock, or adds it to them.

FAIL if it says nothing about them, or says they do not need it.
