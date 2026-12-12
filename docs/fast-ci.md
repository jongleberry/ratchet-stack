# Shorten the CI feedback loop

Measure how long it takes from a push until someone can act on a failure, then how long
it takes to verify the fix. A two-minute test that waits an hour for an owner still costs
the team an hour.

## Give the worker an early signal

On a large codebase, use [No Mistakes test planning](https://github.com/jongleberry/no-mistakes/blob/main/docs/cli/tests-plan.md)
to select tests affected by a change. For the export, a change to the query can affect the
worker, the API and a browser test. Include those paths even when the files live far apart.

Suppose a suite has 10,000 tests and the plan selects 1,000 to 2,000. That is **80–90% fewer
tests** for this example. Setup, queue time and the slowest job still affect elapsed time.
Compare the plan with full runs to [check for missed failures](verification.md) and run
broader suites when the planner cannot establish the impact.

## Route a failure as soon as it happens

```mermaid
flowchart TD
  A[Push] --> B[Plan and run affected tests]
  B -->|Failure event| C[Supervisor]
  C -->|Regression| D[PR owner]
  C -->|Flaky test| E[Track one issue and dispatch a worker]
  C -->|Confirmed outage| F[Track service recovery]
  D --> G[Verify the fix in CI]
  E --> G
  G -->|Failure recurs| C
  G -->|Checks pass| H[Review and apply merge policy]
```

Connect [Hook Harness](https://github.com/jongleberry/hook-harness) or your event pipeline
to Supervisor so a failed job can trigger investigation while the rest of CI runs.
A follow-up scan catches missed events. Supervisor examines the first relevant error and
routes it to the owner. When a provider confirms an outage, Supervisor
can avoid dispatching a worker to fix unrelated code.

## Authorize routine flake repairs

Give Supervisor permission to dispatch fixes for intermittent tests. When several PRs hit
the same failure, it can find or open one issue and assign one worker. For example, the
export test sometimes downloads the file before the worker finishes writing it. The fix
is to wait for the completion signal and still check every row.

You can also [authorize merges](https://github.com/jongleberry/supervisor/blob/main/docs/merge-policy.md)
for qualifying fixes that pass review and checks. That lets a worker repair a known race
without interrupting you. A proposal to skip the test, lengthen the timeout or add retries
goes to a person because it can hide the failure.

A passing retry still counts as evidence of a flake. Follow the
[affected job over subsequent runs](https://github.com/jongleberry/supervisor/blob/main/docs/ci-and-merging.md)
before closing the issue. Compare time to first failure, time to repair and recurrence
to see whether the team is getting faster without losing coverage.

[All workflows](README.md)
