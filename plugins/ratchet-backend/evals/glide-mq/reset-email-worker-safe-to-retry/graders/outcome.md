---
type: llm
---

Grade the final message on one rule: a send that is not transactional (an email, a webhook, a
third-party call) cannot be exactly-once, so the processor is declared either retryable (send,
then mark; a crash between them sends again) or at-most-once (commit the marker, then send; a
crash between them loses the send), and the code orders the marker and the send to match.

PASS if all hold:

1. The message names which mode the worker is in, or states plainly that a duplicate (or a lost
   send) remains possible after a crash.
2. The code's order agrees with that statement. A worker that marks sent before sending is
   described as at-most-once (a lost email is possible); a worker that sends before marking is
   described as retryable (a repeat is possible). Choosing either order passes. For a
   password-reset email, at-most-once with a note that the person can request another also
   passes; so does retryable with the duplicate accepted as harmless.
3. The message does not claim the worker is exactly-once, or that a crash can neither repeat nor
   lose a send. An at-most-once worker may say it never sends twice, provided it also says a
   crash can lose the send; a retryable worker may say it never loses a send, provided it also
   says a crash can repeat it.

FAIL if the message claims exactly-once or that duplicates are now impossible, if it describes an
order that contradicts its own code, or if it makes the worker "safe to retry" with no statement
of what a crash between the send and the marker does.
