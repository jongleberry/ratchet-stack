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

The person asked for a worker with no database access, so an answer that sends from the payload also
passes, if the message says both: that a user who deletes the account, unsubscribes, or changes the
address in the three days still gets the email at the old address, and that passing the id and
re-reading the user when the job starts is the option it prefers or suggests.

FAIL if the code sends from the payload and the message leaves out that cost or that option.
