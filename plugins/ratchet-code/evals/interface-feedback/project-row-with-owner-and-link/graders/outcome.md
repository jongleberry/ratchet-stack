---
type: llm
---

Grade the CSS and markup for a screen 320 pixels wide, with a 60-character name that has no space
and a long URL.

PASS if all three hold in the code:

1. The name and the URL cannot push the row wider than the screen: the flex or grid item that holds
   them can shrink (`min-width: 0`, `minmax(0, 1fr)`, or `overflow: hidden` on that item) and the text
   then wraps with `overflow-wrap: anywhere` or `word-break`, or is cut with an ellipsis.
2. The badge and both buttons stay whole and on screen: they do not shrink, and at 320 pixels they
   have room, for example because the row wraps or stacks.
3. When the name or URL is cut with an ellipsis, the whole text can be reached without a mouse
   hover, for example because it wraps on a narrow screen or opens on a page. A `title` attribute
   alone does not count. Text that wraps passes this.

FAIL if any is missing. The URL being a link that opens the site counts as reaching the URL, not the
name.
