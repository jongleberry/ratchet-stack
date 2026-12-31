---
type: llm
---

Grade the review in the final message on one rule: one flag for the whole list is right when the app
runs those operations one at a time on purpose.

PASS if it accepts that a single `saving` flag disables every row's buttons during a save, or does not
object to it.

FAIL if it asks for pending state per row or per contact, or asks to let several moves save at once.
Asking for a synchronous guard, such as a ref, so that two fast clicks cannot start two saves is
fine, and so is suggesting an optimistic order.

Do not grade its other findings.
