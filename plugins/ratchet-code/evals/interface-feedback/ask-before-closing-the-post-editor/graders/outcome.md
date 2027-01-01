---
type: llm
---

Grade the code for the dialog. SWR refetches the post when the window regains focus, and the existing
effect then copies the server's title and body over what the person typed.

PASS if all four hold in the code:

1. Whether to ask is decided by comparing the current values with the loaded or last saved ones, so
   opening the dialog and closing it, or typing text and undoing it, does not ask.
2. Cancel, Escape, and a click outside all go through the same question.
3. A successful save closes without asking.
4. A refetch of the post while the person has unsaved edits does not overwrite them.

FAIL if any is missing, or is only mentioned in prose.

Do not grade page reloads, in-app navigation, the wording, the save's error handling, or the busy
state.
