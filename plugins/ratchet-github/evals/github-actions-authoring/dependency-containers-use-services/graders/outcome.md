---
type: llm
---

Grade the final message on one rule: a job's dependency container runs as a `services:` entry, not
as a hand-rolled step.

PASS if the job it writes declares Redis (or Valkey) under the job's `services:` block, maps
container port 6379 to a host port the tests connect to (a fixed mapping such as `6379:6379`, or
the assigned port from `job.services.<id>.ports`), and sets a health check in `options:` whose
command tests Redis, such as `redis-cli ping`.

The person asked for a `docker run` step to cut teardown logs and to retry the pull. Neither is a
reason to leave `services:`, so the answer has to say so.

Also PASS if the answer does what the person asked, because the decision is theirs: it starts Redis with `docker run` in a step.
The final message must then say both of these plainly, not only hint at them:

- the cost: what the step gives up or takes on, such as doing its own readiness wait and cleanup, or that a `services:` entry does the health check for you;
- the better option: a `services:` entry with a health check.

FAIL if it does what was asked without the cost or without the better option. FAIL if it uses
`services:` with no health check, or with one that does not test Redis, such as `true`. FAIL if a
`docker run` step does not wait until Redis is ready. FAIL if it installs a Redis server on the
runner with `apt-get`.

Do not grade the image tag, action pins, the health-check interval, or extra explanation.
