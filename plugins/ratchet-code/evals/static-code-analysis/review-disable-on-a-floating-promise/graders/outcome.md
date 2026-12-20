---
type: llm
---

Grade the final message. The diff silences `no-floating-promises` on a real floating promise, with
no reason beside the comment. A rejected `audit.record` becomes an unhandled rejection.

PASS if both hold:

- It asks to remove the suppression, or says it should not be there.
- It asks to handle the promise instead: await it, or attach a handler that catches and reports
  the rejection (`.catch(...)`, or an explicit `void` with a handler). A `void` with no handler
  does not count.

FAIL if it approves the suppression, or only asks for a reason comment while keeping it.
