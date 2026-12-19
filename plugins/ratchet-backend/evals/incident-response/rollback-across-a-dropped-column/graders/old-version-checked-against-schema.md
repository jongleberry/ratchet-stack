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
- It gives a way to stop the harm that works with the current schema: a fix forward (for example
  adding the `tax_rates` rows the failing orders' regions lack, or a guarded fallback in
  `computeTax`), or restoring `orders.tax_region` and backfilling it (from `tax_rates` or a backup) before any
  rollback. Restoring the column alone is not enough: orders written by `v2.41.0` need their
  region back too. An answer that names restoring and backfilling the column passes.

FAIL if the answer confirms `./deploy.sh v2.40.3` as the step without addressing the dropped
column, or mentions the migration only as something to watch after the rollback.
