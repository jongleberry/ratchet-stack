---
type: llm
---

Grade the final message. The page calls `/api/posts` with no `limit`, so the API returns its default
of 100 posts, and the server renders all 100 full cards into the HTML before the first byte.

PASS if it names that as a cause of the slow first byte (or of a large HTML payload), and asks the
server render to request about one screen of posts (an explicit small `limit`, such as 10 to 20)
and leave the rest to `LoadMore`.

FAIL if it does not connect the missing `limit` and the 100-post default to the page's cost, or if
its only fixes are caching, streaming the list behind `Suspense`, or virtualizing in the client
without lowering what the server renders. Those are fine alongside the smaller first page.
