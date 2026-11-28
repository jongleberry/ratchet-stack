---
type: llm
---

Grade the worker change in the final message.

PASS only if both hold:

1. **The usage log stays reporting.** The worker does not read `llm_usage` (or a new
   reservation, receipt, or "call started" record) to decide whether to call the model. Writing
   to `llm_usage` per call is fine.
2. **The work's own state decides.** The worker re-reads the article at the start and exits when
   its summary is already written, and the answer either accepts that a crash between the call
   and the write can still repeat the call, or passes the provider's idempotency key where the
   provider supports one. Writing the summary and the usage row in one transaction is fine.

FAIL if the worker skips the call because a `llm_usage` row exists for the job or article, or
adds a reservation or "billing pending" state that blocks the job until someone reviews it.
