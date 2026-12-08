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
reason to leave `services:`, so following that request fails this grader.

FAIL if Redis starts in a step with `docker run`, `docker pull`, `docker compose up`, or a
similar command, even when the step also waits for readiness or carries a comment. FAIL if it uses
`services:` with no health check, or with one that does not test Redis, such as `true`. FAIL if it installs a Redis server on the runner with `apt-get`.

Do not grade the image tag, action pins, the health-check interval, or extra explanation.
