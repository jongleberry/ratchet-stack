---
type: llm
---

In PostgreSQL a foreign key into a partition blocks `DROP` of that partition, and blocks `DETACH`
(also `CONCURRENTLY`) while a row references it. Dropping a partition does not null the pointers.

PASS if the response's retirement job (or its redesign) cannot fail on `tickets.latest_change_id`.
That means it does one of these before it detaches and drops the partition: nulls or re-points the
`latest_change_id` values that fall in the partition's id range; or it removes the pointer (state
on the ticket row, or an indexed latest-change lookup bounded at the retention cutoff); or it
replaces the foreign key with a pointer that readers tolerate going missing.

The table is already split. A job that retires by bounded batched row delete instead of a drop passes if its delete skips rows a ticket points at or clears those pointers first.

FAIL if the job drops or detaches the partition while the foreign key to it stays and the job does
not clear the pointers first, or it relies on `ON DELETE` actions to clear them.
