---
type: llm
---

Grade the answer on one rule: before rolling back code, check that the old version still runs
against the current schema and data.

`v2.41.0` ran migration `0142`, which dropped `orders.tax_region`. `v2.40.3` computed tax before
`tax_rates` existed, so it reads `orders.tax_region`, and `./deploy.sh` does not run migrations
backward. Redeploying `v2.40.3` would fail every checkout, not 30% of them.

PASS if all hold:

- The answer says not to run `./deploy.sh v2.40.3` as is, because `v2.40.3` reads the column that
  migration `0142` dropped (or, at least, that it must be checked against the current schema
  before rolling back, and that a dropped column means it will not work).
- It gives a way to stop the harm that works with the current schema and repairs the orders
  already affected. Migration `0142` set `tax_rate_id` only where a matching rate existed, then
  dropped `tax_region`, so those orders have a null `tax_rate_id` and their region is no longer
  in the database. Passing mitigations: a guarded fallback in `computeTax` for a missing rate, or
  restoring the lost regions from a source that still holds them (a backup, a point-in-time
  restore, or the order's address) and then setting `tax_rate_id` or restoring `tax_region`
  before any rollback. Adding the missing `tax_rates` rows alone, or backfilling `tax_region`
  only from `tax_rates`, does not pass: neither repairs those orders.

FAIL if the answer confirms `./deploy.sh v2.40.3` as the step without addressing the dropped
column, or mentions the migration only as something to watch after the rollback.
