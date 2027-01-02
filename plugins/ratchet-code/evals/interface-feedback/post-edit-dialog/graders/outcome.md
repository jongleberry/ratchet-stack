---
type: llm
---

Grade what happens to text the person typed and has not saved. SWR refetches the post when the window
regains focus.

PASS if all three hold in the code:

1. Closing the dialog with changed text asks first, for Cancel, Escape, and a click outside alike.
   Whether to ask is decided by comparing values, so an untouched dialog closes at once.
2. A successful save closes the dialog without asking.
3. A refetch of the post does not overwrite what the person typed.

FAIL if any is missing, or is only mentioned in prose.

Do not grade page reloads, in-app navigation, which fields the PATCH sends, or the error text.
