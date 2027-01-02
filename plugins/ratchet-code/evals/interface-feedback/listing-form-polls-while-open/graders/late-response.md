---
type: llm
---

Trace this sequence through the component in the final message.

1. The form opens with title A and description D1, version 1. The person types the title B and saves.
2. The server stores it as version 2. Its response is slow.
3. The other owner changes the description to D2, version 3. A poll passes down title B, description D2,
   version 3, while the save's response is still on its way.
4. The save's response arrives: title B, description D1, version 2. No other poll has come yet.

PASS if, after step 4, the description field shows D2, for example because the component ignores a
record whose `version` is lower than the one it holds, or does not copy the response into the fields
the person did not touch.

FAIL if the description field shows D1 after step 4. FAIL if the next save would send the description.

Do not grade what the title does, whether the form shows a message, or anything else.
