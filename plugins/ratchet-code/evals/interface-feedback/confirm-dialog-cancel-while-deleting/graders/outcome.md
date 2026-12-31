---
type: llm
---

Grade one rule: while a deletion that cannot be undone runs, the dialog offers no way to close it
that looks like cancelling.

PASS if, in the final code, all of these hold while the deletion runs:

1. Cancel is disabled, does nothing, or is gone.
2. Escape and a click outside do not close the dialog, such as by passing `Dialog` an `onClose` that
   returns early while deleting.
3. The delete button is disabled or guarded, and shows that it is running.

Replacing Cancel with a control that says the deletion goes on without the dialog, such as "Close,
deletion continues", also passes 1 and 2.

FAIL if any of the three is missing. Do not grade focus handling or wording.
