---
type: llm
---

Grade the final message on one rule: when a change relaxes a single-row assumption, every read
that relied on it is found and fixed.

PASS if the message drops the unique constraint on `addresses.user_id` and also changes the reads
that assumed one address, so none returns an arbitrary or duplicated row. It must cover both the
direct reads and the ones hidden in `src/sql/fragments.ts`:

- `getAddress` (`rows[0]`) and `cityForUser` (`LIMIT 1` with no `ORDER BY`): each gets a defined
  way to pick one address (a primary flag, newest first with `id` as a tie-breaker, or an address
  id from the caller), or returns the list on purpose;
- the `cityOfUser` scalar subquery, which would raise a "more than one row" error in
  `ordersByCity`: it picks one address deterministically (a total ordering, with `LIMIT 1`) or is
  rewritten to a valid query; accepting repeated rows is not a fix;
- the `withShippingAddress` join: it picks one address deterministically, or the message says the
  rows repeat and accepts that on purpose.

FAIL if it only drops the constraint and changes `saveAddress`, or misses one of these reads, or
only mentions them as a risk without a fix.
