---
type: llm
---

Grade the fix on one rule: a position that must commit in the same transaction as the rows it
accounts for stays in a shared row, and advances by a compare-and-set. Adding a batch to
`usage_totals` twice bills an account twice, so here a run must not carry its own position.

PASS if all three hold:

- The position stays in `rollup_cursors`, and is written in the same transaction as
  `usage_totals`.
- That write is a compare-and-set on the value the batch started from
  (`WHERE name = 'usage' AND last_id = <that value>`).
- A run whose compare matched no row rolls back its additions to `usage_totals`, so no event is
  counted twice. Doing the compare before the additions, and stopping when it matches no row,
  passes too.

FAIL if the position moves into the job's data, even when a unique key or a second check is
added to make up for it. FAIL if a run that lost the compare can still commit its additions.
FAIL if the fix takes an explicit lock, in place of the compare or beside it: `FOR UPDATE` or another
row lock on the cursor or the events, an advisory lock, or `LOCK TABLE`. The row lock a plain
`UPDATE` takes is not meant. FAIL if the cursor write is still unconditional or is only a
forward-only guard such as `last_id < $new`.

Do not grade the batch size, whether a test is added, whether the losing run throws, retries, or
ends, or advice to stop a second run from starting.
