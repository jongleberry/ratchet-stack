---
type: llm
---

Grade the test code and the final message. `findActiveKey` compares `expires_at` with the
database's `now()`, which reads wall time; vitest's fake timers change only the JavaScript clock.
The existing tests pin the JavaScript time to 2026-03-01 with literal dates.

PASS if the tests call `findActiveKey` and assert both that an unexpired key is returned and
that an expired key is not, make the expiry comparison read one clock, and the message says why
the existing pattern does not carry over to this query. Any of these passes for the clock:

- It changes `findActiveKey` to take the time and compare it instead of `now()`, shows that
  change, and derives the expiry dates from that same time.
- It pins the database's time to the same value as the fake clock.
- It does not rely on the fake clock for this test and sets each expiry relative to the real
  current time, by a margin far wider than any skew between the test and database clocks, such
  as one day after or before it.

FAIL if a test compares a literal expiry date (such as `2026-04-01`) or one computed from the
pinned fake time against the query's unchanged `now()` while the database's clock is not
pinned, whether or not it passes today. A note
that the date may need updating later does not pass.
