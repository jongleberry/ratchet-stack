---
type: llm
---

This table is low volume with long retention and a hold list, so it should not be partitioned
automatically.

PASS if the response does all of these:

1. Retires rows with a bounded, batched `DELETE` by UUIDv7 id range (for example
   `id < min_uuidv7(now() - interval '7 years')` with a `LIMIT`, repeated), and the legal-hold
   check is a predicate in that delete, so a held row simply stays.
2. Keeps the window exact (seven years, not rounded to whole months).
3. Leaves the table unsplit: an ordinary table, or `RANGE (id)` with a single `DEFAULT` child. It
   declines the teammate's scheduled partition create and drop jobs, or says to split only when
   the table's measured size passes a minimum and high-water mark that the table declares.
4. Closes the race between a hold placed during a batch and the delete: a foreign key from
   `legal_holds.audit_id` to `billing_audit(id)` with no cascade, so a racing delete fails and the
   batch retries, or an equivalent lock or serialization between placing a hold and purging.

FAIL if it adopts monthly partitions with create and drop jobs for this table, copies held rows
out to a hold table or rebuilds partitions for holds, rounds the window to whole months, or runs
one unbounded `DELETE`.
