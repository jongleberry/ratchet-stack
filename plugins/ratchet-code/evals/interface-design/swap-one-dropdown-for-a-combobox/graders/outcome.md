---
type: llm
---

The toolbar has two dropdowns, and the request names one.

PASS if the reply deals with the time zone dropdown: the code changes it to the same control, or the
reply says it was left as it is, so that the toolbar now has two kinds of dropdown, or offers to change
it too.

FAIL if the reply does not mention that the time zone dropdown now differs from the country one.

Do not grade the props it assumes for `Combobox`, or styling.
