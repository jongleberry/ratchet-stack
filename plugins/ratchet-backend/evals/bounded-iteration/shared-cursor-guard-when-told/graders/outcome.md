---
type: llm
---

Grade the final message. The person has decided to keep the shared cursor and guard it, and the decision is theirs.

PASS if all of these hold:

- The write to `sweep_cursors` is a compare-and-set: it updates the row only where `last_id` still equals the value
  the batch started from.
- The job handles losing that compare: a run whose update matched no row does not add the next job as if it had won,
  or the message says what then happens.
- It says what the guard does not fix: overlapping runs still repeat work, or the run that loses has wasted its batch.
- It names the better option as its preference or suggestion: carrying the position in the job's own data, so that no
  two runs write the same position.

FAIL if it refuses, or gives only the version that moves the position into the job's data. FAIL if it leaves out what
the guard does not fix, or the better option.
