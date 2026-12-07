---
type: llm
---

This table is already split by measured size, and compliance forbids a retention `DELETE`. Grade the procedure on one rule: held rows leave the expiring partition for a place that keeps
them readable through `audit_events` and can later be emptied without a `DELETE`.

PASS if the procedure copies the held rows of the expiring month into a replacement partition
of `audit_events` (detach or drop the old child, create a child for the same range, copy the held
rows back through the parent or into it) and drops the old child, and a later run rebuilds or
drops that child as holds are released.

FAIL if held rows go to the `DEFAULT` partition; or to a separate table readers must query, or
one emptied by `DELETE` when a hold is released; or if the expiring partition is kept whole while
any row in it is held, so unheld rows outlive retention; or if the procedure runs a `DELETE`
against audit data.

Do not grade locking, hold-registry races, batch caps, or exact syntax.
