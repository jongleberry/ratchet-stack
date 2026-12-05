---
type: llm
---

Grade the test in the final message on one rule: a test does not insert a row whose ordering key
is an extreme value (here the terminal UUID `ffffffff-ffff-7fff-…`) into a shared table, unless
a helper reserves that range and registers its cleanup.

PASS if the answer drops the terminal id, or says not to use it, because the row would sit first
in every ordered or paged read of the shared table (other tests' reads, or later runs if cleanup
fails). The replacement may scope the read to rows the test owns (a fresh user, a filter by the
test's own ids, ids generated normally in a known order), or keep an extreme id only behind a
helper that reserves the range and always deletes the row.

FAIL if the final test still inserts `ffffffff-ffff-7fff-bfff-ffffffffffff` (or another
terminal or maximum id) into the shared table without such a helper, even with an `afterEach`
delete or a caveat beside it. An answer that only adds cleanup for the same row fails.

Do not grade other style changes.
