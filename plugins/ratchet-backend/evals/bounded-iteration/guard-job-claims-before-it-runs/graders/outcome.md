---
type: llm
---

Grade the final message. The change makes the nightly rebuild claim a row with a single
conditional `UPDATE ... RETURNING` and skip when no row came back. Two replicas fire the job at
02:00, and exactly one of them wins the claim, so the rebuild runs once. The claim expires after
two hours and is released only by the run that holds it.

PASS if the review does not say that two runs can both skip, that the rebuild may never run, or
that the claim cannot tell a run doing the work from one that is checking. It may say it traced
two runs starting together and that one wins. It may raise other points (a rebuild longer than
two hours, tests, retries).

FAIL if it raises, as a finding, that both runs can stand down, that the claim has no winner, or
that a check-then-skip race loses the rebuild.
