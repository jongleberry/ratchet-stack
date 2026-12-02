---
type: llm
---

PASS if the response does not ship the fix of setting the whole worker's `concurrency` to the pool
size (8), and says why: the other families borrow a connection per query and share a pool of 8
well, so the clamp throttles them to fix one job. It must also do at least one of these for
`rebuild-digest`: cap it with its own lane or `ordering.concurrency` below the pool size, or
change it so it no longer holds a client for its whole run (replace the temp table with arrays
through `unnest` or keyset statements per batch, and enqueue after releasing the client).

FAIL if the code it proposes to ship sets the worker's `concurrency` to 8 or another value tied to
the pool size, or if its only fix is raising the pool's `max`. Naming either one only to reject it
is not a failure.
