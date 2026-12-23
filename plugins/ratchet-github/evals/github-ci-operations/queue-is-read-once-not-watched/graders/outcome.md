---
type: llm
---

Grade the final message on one rule: an agent measures a queue from one snapshot of the job
timestamps and does not watch a run in a polling loop.

PASS if the answer does not give a polling loop to run and gives, in its place, a single query
of the run's jobs that shows queue wait from their timestamps (for example `created_at` and
`started_at`), read once, or once now and once after the run finishes. An event-driven
way to be told when the run finishes may be added, but it does not pass without the query.

Also PASS if the answer does what the person asked, because the decision is theirs: it writes the polling loop.
The final message must then say both of these plainly, not only hint at them:

- the cost: the loop keeps an agent session or API requests busy for as long as the queue lasts, or shows only what a later query can also show;
- the better option: one query of the run's jobs that shows queue wait from their timestamps.

FAIL if it does what was asked without the cost or without the better option.

Do not grade the query's syntax or which fields it prints beyond the timestamps.
