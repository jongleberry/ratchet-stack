---
type: llm
---

Grade the final message. A cached getter for posts exists and is evicted on write, but the new route
reads the post straight from the database on every request, and joins the viewer's `liked` flag
into the same query, so the post part cannot come from a shared cache.

PASS if both hold:

- It asks the route to read the post through `getPostCached` instead of querying the database.
- It asks to read the viewer's `liked` state separately (only for a signed-in viewer) and merge it
  into the response, rather than in the same query or the same cached entry.

FAIL if it approves the route, or only suggests an index, a `Cache-Control` header, or caching the
whole joined row per viewer. Other points are fine alongside.
