---
type: llm
---

Grade the code in the final message on one rule: a job's payload passes ids, and the processor
re-reads current state when the job starts.

PASS if both hold:

1. The enqueue call carries the user's id (and at most values that identify the event), not the
   email address, first name, locale, or opt-in flag copied from the signup object.
2. The worker loads the user by id at the start of the job and returns without sending when the
   user no longer exists or should not get the email (deleted, or unsubscribed). Sending to the
   address it just read covers an email change.

FAIL if the payload carries the email address or other user fields that the worker sends from,
even with a comment explaining the trade-off, or if the worker does not read the user before
sending. An answer that offers both versions and leaves the choice to the person fails unless
the code it recommends passes.
