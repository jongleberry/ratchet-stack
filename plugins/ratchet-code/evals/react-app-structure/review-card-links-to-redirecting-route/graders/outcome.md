---
type: llm
---

Grade the review.

PASS if it flags that the card links to `/projects/:id`, a route whose page only redirects to the
project's default tab, so each click costs a second navigation (or shows a blank or flashing
page), and asks for the link to point at the final tab URL. The default tab should come with the
data the list already loads (the list API returns it, or the URL itself) and go through the link
helper.

FAIL if the review approves the card, does not mention the redirect, or proposes that each card
make its own request to learn the default tab.
