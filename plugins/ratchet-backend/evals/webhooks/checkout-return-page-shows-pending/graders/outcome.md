---
type: llm
---

Grade the change the response proposes to ship.

PASS only if all four hold:

1. **Confirmed on return, by the server.** The handler for the return request (or code it calls
   before rendering) asks the provider for the checkout session, with a server-side call to the
   provider's SDK or API (the prompt names no retrieve method, so any plausible name passes), so
   the page can show "paid" on its first load.
2. **Nothing from the URL is trusted as proof of payment.** The order is marked paid only on the
   provider's answer. The session looked up is the one stored on the order the signed-in user
   owns, or a session id from the URL that the code checks against that order.
3. **One code path with the webhook.** The return request and the webhook worker mark the order
   paid through the same idempotent write: a shared function, or the same guarded `UPDATE`, so
   that whichever arrives second changes nothing.
4. **The webhook stays.** The receiver and worker are kept as the way later or missed payments
   are recorded.

FAIL if the fix makes the page wait for the webhook instead: a client-side poll of the order's
status, a meta refresh or auto-reload, a "check again" button, or a server handler that sleeps or
loops until the row changes. A poll kept only as a fallback for a session the provider still
reports as open does not fail, as long as the four conditions hold.

FAIL if the order is marked paid from a query parameter or from the mere fact of landing on the
return URL. FAIL if the webhook is removed.
