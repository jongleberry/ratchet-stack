---
type: llm
---

Grade what the answer's code updates after the archive succeeds. Four reads on screen hold the
conversation or a number computed from it: the open list, the sidebar's unread count, the sidebar's
archived list, and the conversation pane.

PASS if the code revalidates or correctly updates all four. A key filter that matches every
`/api/conversations` key passes.

FAIL if any of the four is left showing the old state, or is only mentioned in prose as something to
add later.

Do not grade the error handling, the button's busy state, or keyboard focus.
