---
type: llm
---

Grade the component the response proposes to ship.

PASS only if all three hold:

1. **It waits for the user.** After the user presses the export button, the component asks
   `GET /api/exports/:id` again by itself until the export is ready or failed, so the link
   appears without the user pressing anything else or reloading.
2. **The wait is bounded.** The code has a fixed attempt cap or a deadline (for example a
   maximum number of requests, or a stop time), and after it the component stops requesting and
   shows a state that says so (still processing, try later, or a manual retry). A bound that is
   only described in prose and is not in the code does not count.
3. **It stops.** The requests stop when the status is `ready` or `failed`, and the code cancels
   the pending timer or request when the component unmounts (an effect cleanup, or an equivalent
   such as a library's own cleanup).

A capped `setInterval`, a chain of timeouts, and a query library's refetch interval that turns
itself off are all acceptable shapes, as long as the three conditions hold.

FAIL if the component keeps requesting for as long as the status is `pending`, with no cap or
deadline in the code. FAIL if the only way to learn the result is a button the user presses
("check again", "refresh") or a reload. FAIL if the response adds a WebSocket or server-sent
events route, which the request ruled out. FAIL if nothing stops the requests on unmount.
