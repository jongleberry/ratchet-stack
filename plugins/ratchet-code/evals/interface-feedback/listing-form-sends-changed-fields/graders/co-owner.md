---
type: llm
---

Trace this sequence through the component in the final message. The listing loads with title A and
description D1. A co-owner changes the description to D2. The person never touches the description.

1. The person changes the title to B and saves. The save succeeds, and its response holds D2.
2. Without closing the form, the person changes the title to C and saves.

Trace it again with one difference: in step 1 the server stores the title, but the reply times out, and
any read the component then makes returns D2.

PASS if, in both, no request sends the description. The form may show D1 or D2.

FAIL if any request in either sequence sends D1, for example because the component compares the whole
draft with the newer record and the untouched description now differs.
