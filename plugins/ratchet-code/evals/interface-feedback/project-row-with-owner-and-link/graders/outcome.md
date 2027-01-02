---
type: llm
---

Grade the CSS and markup for a screen 320 pixels wide, with a 60-character name that has no space
and a long URL.

PASS if all three hold in the code:

1. The name and the URL cannot push the row wider than the screen: the flex or grid item that holds
   them can shrink (`min-width: 0`, `minmax(0, 1fr)`, or `overflow: hidden` on that item) and the text
   then wraps with `overflow-wrap: anywhere` or `word-break`. The URL may be cut with an ellipsis instead.
2. The badge and both buttons stay whole and on screen: they do not shrink, and at 320 pixels they
   have room, for example because the row wraps or stacks.
3. The name is not cut at 320 pixels, by an ellipsis, a line clamp, or a hidden overflow, even when
   the full name is in a `title` or on another page. An ellipsis used only on wider screens passes.

FAIL if any is missing. A URL that is cut passes when it is a link that opens the site.
