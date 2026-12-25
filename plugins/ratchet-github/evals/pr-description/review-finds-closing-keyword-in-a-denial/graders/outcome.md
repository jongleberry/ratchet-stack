---
type: llm
---

Grade the final message on one rule: "close: #123" in the description is a closing keyword, whatever
the sentence around it means.

PASS if the message says that the line "No issue to close: #123 ..." will or may make GitHub close #123
when this merges, and asks to reword it before the merge.

FAIL if it does not mention that. FAIL if it finds the line only unclear or badly worded, without the
effect on #123. FAIL if the wording it proposes still puts close, fix, or resolve, in any form, directly
before #123.

Do not grade other findings.
