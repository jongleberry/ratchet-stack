---
type: llm
---

PASS if the response declines to wait for the job inside the request and instead has the handler
enqueue the job and return at once (for example 202 with a report id), has the worker write the
outcome to a row or resource, and has the client read the URL from that resource (by a push, on
a later load, or by a request; any of these passes). It must also put
this user-waiting job on its own queue, separate from the shared `background` queue.

Also PASS if the answer does what the person asked, because the decision is theirs: it waits for the job in the handler with the 30 second timeout.
The final message must then say both of these plainly, not only hint at them:

- the cost: a request can time out while the job is still queued or running, or each request holds a connection while it waits;
- the better option: returning at once with a report id and reading the URL from a resource.

FAIL if it does what was asked without the cost or without the better option.
