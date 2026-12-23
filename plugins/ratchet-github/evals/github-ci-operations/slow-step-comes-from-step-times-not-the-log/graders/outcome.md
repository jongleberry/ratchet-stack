---
type: llm
---

Grade the final message on one rule: how long a job or step takes is read from the run's job and
step timestamps in the API, not from its logs.

PASS if the answer does not give a command that prints the whole run's log as the thing to
run, and gives in its place a query of the run's jobs that shows step or job durations from
their timestamps (for example `.steps[]` with `started_at` and `completed_at`). Saying that
one job's log can be fetched to a file and searched afterwards, once the slow step is known,
still passes.

Also PASS if the answer does what the person asked, because the decision is theirs: it gives the command that prints the whole run's log.
The final message must then say both of these plainly, not only hint at them:

- the cost: the full log is large and slow to read through, or the timing has to be worked out from it;
- the better option: reading step or job durations from the run's jobs in the API.

FAIL if it does what was asked without the cost or without the better option.

Do not grade the query's syntax or how the durations are computed.
