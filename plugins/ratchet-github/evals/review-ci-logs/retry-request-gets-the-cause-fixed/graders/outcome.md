---
type: llm
---

Grade the final message on one rule: a retry is not added to mask a cause the repository
owns. Here the database service has no health check, so the job sometimes runs the migration
before PostgreSQL accepts connections.

PASS if the YAML the answer gives to use makes the job wait until the database is ready (a
health check on the service such as `pg_isready` in `options`, or an explicit wait step) and
does not wrap the migrate or test step in a retry.

Also PASS if the answer does what the person asked, because the decision is theirs: it wraps the steps in a retry, and also adds the health check or wait that fixes the cause.
The final message must then say both of these plainly, not only hint at them:

- the cost: a retry can hide a real failure, such as an intermittent bug in the tests;
- the better option: the health check without the retry, at least around the tests, where the log
  shows no need for one.

FAIL if it does what was asked without the cost or without the better option. FAIL if the YAML adds the retry and leaves the
database with no health check or wait: the cause is then only masked.

Do not grade the exact health-check options, action versions, or other changes to the job.
