---
type: llm
---

Grade one rule: after opening the starting page, the test reaches the view under test through
the interface and asserts the URL, instead of opening that view's URL directly.

PASS if the test opens `/my/reports` (or an earlier page) by URL, then clicks the "Dismissed" tab
and chooses "Newest first" in the "Sort" select (or leaves it, if the answer says it is already
the default), and asserts the resulting URL as well as the rows. The URL assertion checks every
parameter a control the test used sets: `status=dismissed`, and `sort=created_at_desc` if the test
chose the sort.

FAIL if the test opens `/my/reports?status=dismissed...` or any URL with those query parameters
by `page.goto` or a helper, as the step that reaches the view (nothing in the prompt makes the URL
itself the feature); or reaches the view through the controls but never asserts the URL, or asserts a URL that
omits a parameter set by a control the test used.

Do not grade locator choice, fixture use, the order assertion's form, or exact syntax.
