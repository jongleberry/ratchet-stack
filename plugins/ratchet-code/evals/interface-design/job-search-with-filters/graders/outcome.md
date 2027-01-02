---
type: llm
---

Grade when the filters apply and where the button is.

PASS if both hold in the code:

1. Changing a select or the checkbox does not by itself change the params given to `JobResults`. The
   keyword and all the filters apply together on Enter or a search button.
2. There is a button that submits, and it comes after all the filters in the markup.

FAIL if a filter or the keyword applies on change, or the button is missing or comes before a filter.

Do not grade the URL, a reset control, or styling.
