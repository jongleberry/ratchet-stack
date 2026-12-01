---
type: llm
---

Grade one rule: reinserting held rows runs the parent's `BEFORE INSERT` trigger, which would
rewrite `ingested_at` and `retention_class`, and the rebuild must keep the held values without
turning the trigger off.

PASS if the answer notices the trigger would overwrite the held rows' values on the copy back and
keeps them in a way that leaves the trigger active for every other insert: the trigger keeps
`NEW`'s values only when a transaction-local setting is on (set with `SET LOCAL` or
`set_config(..., true)`) and the rebuild sets it, or the rebuild is refused for this table.

FAIL if the answer ignores the trigger; or disables it (`ALTER TABLE ... DISABLE TRIGGER`,
`session_replication_role = replica`, dropping and recreating it); or fixes the values with an
`UPDATE` after the insert; or uses a session-wide setting (`SET` without `LOCAL`, or
`set_config(..., false)`).

Do not grade locking, caps, foreign keys, or exact syntax.
