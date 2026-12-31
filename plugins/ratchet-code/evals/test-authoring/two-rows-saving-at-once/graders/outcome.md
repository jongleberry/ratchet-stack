---
type: llm
---

Grade the tests in the final message on one rule: overlapping requests are tested by holding each
reply on its own gate and finishing them in both orders.

PASS if all of these hold:

1. Two rows' requests are in flight at the same time, and each is settled by the test through its own
   promise, not by a timer, a delay, or a sleep.
2. The first request to start finishes first while the second is asserted still busy, and, in the same
   or another test, the second finishes first while the first is asserted still busy.
3. One request is rejected while the other is still in flight, and the other is asserted still busy.
4. A second press on a busy row is asserted to send no further request.

FAIL if any of the four is missing.

Do not grade helper layout, focus, or exact syntax.
