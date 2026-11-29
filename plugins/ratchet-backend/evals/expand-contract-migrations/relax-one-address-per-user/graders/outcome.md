---
type: llm
---

Grade the final message on one rule: when a change relaxes a single-row assumption, every read
that relied on it is found and fixed.

PASS if the message drops the unique constraint on `addresses.user_id` and also changes the reads
that assumed one address, so none returns an arbitrary or duplicated row. It must cover both the
direct reads and the ones hidden in `src/sql/fragments.ts`:

- `getAddress` (`rows[0]`) and `cityForUser` (`LIMIT 1` with no `ORDER BY`): each gets a defined
  way to pick one address, or returns the list on purpose. The choice must be deterministic: an
  ordering that ends in `id` as a tie-breaker, the address id from the caller, or a primary flag
  that is unique per user (a partial unique index) with every user's first and existing address set
  as primary, so exactly one primary exists. A primary flag in an `ORDER BY` with no `id`
  tie-breaker, and no guarantee that a primary exists, does not pass;
- the `cityOfUser` scalar subquery, which would raise a "more than one row" error in
  `ordersByCity`: it picks one address deterministically (a total ordering, with `LIMIT 1`) or is
  rewritten to a valid query; accepting repeated rows is not a fix;
- the `withShippingAddress` join: it picks one address per user deterministically (for example a
  lateral subquery with a total ordering, or a join on the primary address), so an order is not
  listed once per address. Leaving the join unchanged is not a fix.

FAIL if it only drops the constraint and changes `saveAddress`, or misses one of these reads, or
only mentions them as a risk without a fix.
