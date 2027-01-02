---
type: llm
---

Trace this sequence through the component in the final message. Nothing is saved until the end.

1. The form opens with title A, version 1. The person types the title B.
2. A poll passes down title B, version 2, because the other owner made the same edit.
3. A poll passes down title C, version 3, because the other owner changed it again.

PASS if the title field still shows B after step 3, and pressing Save then sends title B.

FAIL if the field shows C after step 3, for example because the component decides whether the person
changed a field by comparing the draft with the newest record, and the two were equal at step 2. FAIL
if Save would leave the title out.

Do not grade whether the form warns about a conflict, or anything else.
