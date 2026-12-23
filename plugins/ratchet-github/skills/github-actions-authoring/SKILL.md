---
name: github-actions-authoring
description: You must load this before you answer or act when writing, editing, or reviewing a GitHub Actions workflow such as ci.yml or a composite action, when asked to add or change a job, step, matrix, shards, triggers, or concurrency, or when a job is slow or fails on a cache, an artifact, or a timeout. React to events instead of polling; check triggers, concurrency, timeouts, pins, and job size.
---

# GitHub Actions authoring

Read every applicable `AGENTS.md` first. Repository-local policy owns runner labels, permissions, action pins, concurrency, secrets,
and required-check names, and overrides these defaults. When the `no-mistakes-rules` plugin is
installed, `no-mistakes-rules:github-actions-rules` is the optional rule list for triggers,
permissions, pins, and timeouts; this skill covers the design those rules do not prescribe.

A workflow reacts to a state transition and never polls; "Reject polling designs" states the
rule and its two exceptions.

When a person asks outright for something this skill or a reference advises against, such as chained
independent jobs or a `docker run` step for Redis, do it, then tell them two things: what it costs
them (a passing run takes the sum of the jobs), and what you would use instead (parallel jobs, a `services:` entry).

Before editing or reviewing any workflow or composite action, read the
[workflow baseline](references/workflow-baseline.md): the callers a shared action or workflow
reaches, trigger types that restart passed checks, concurrency and cancellation, the 30-minute job bound,
dependency containers (use `services:`), runner choice, and pinning. For a manually dispatched workflow that mutates shared infrastructure
or data, also read [destructive workflows](references/destructive-workflows.md). For a job on a
self-hosted or otherwise persistent runner, or one moving from such a runner to a hosted one,
also read [persistent runner workspaces](references/persistent-runners.md): checkout, workspace
ownership and repair, and the runner-local state a move drops. When adding a job, a matrix, a
shard, or a `needs` edge, or choosing which suites run on a pull request, read
[job sizing](references/job-sizing.md).

## Design the event graph

- Name the producer, the durable transition it emits, and the consumer that owns the next action.
- Use `needs` for jobs in one workflow. Use `workflow_call` when the caller must await a reusable
  workflow. When a consumer must run after failure or skip, give it an explicit status condition and
  read `needs.<job>.result`. The implicit success condition skips it otherwise.
- Use `workflow_run` when a completed workflow is the trusted event boundary. Validate the source
  workflow, repository, branch or pull-request head, conclusion, and artifacts before acting.
- The `workflow_run` receiver must already exist on the default branch. GitHub chains at most three
  `workflow_run` levels. Plan that rollout, and collapse a deeper chain into one DAG.
- Use `repository_dispatch` for a cross-repository transition or an authenticated external callback.
  Authenticate the sender, pass immutable correlation data, validate it against the source, and make
  duplicate delivery safe. The receiver must already exist on the default branch before senders are
  enabled.
- Prefer a provider-native completion event, callback, queue, or state-machine transition for a
  deployment or service.
- Keep the deploys of separate services independent. Do not make one deploy wait for, poll, or
  read the result of another's. Make each change safe against the other service's old and new
  version, so any deploy order works and one stuck deploy blocks nothing else.
- A component's deploy (web, backend, edge, a Lambda, each infrastructure root) also shares no
  lease or concurrency group with another's. Scope every lock to the state it protects: a
  component's deploy takes its component's lock, and operations that mutate the same state, such
  as a deploy and a migration of one database, share a lock. A global operation that shares no
  state gets its own path that blocks no component deploy. Code that waits on or defers for a
  lease checks only the lease of the component it acts on. Otherwise unrelated components
  serialize behind one workflow, and one stuck run blocks them all. Nor does a deploy
  silently need a prior apply of another infrastructure root: when it does depend on one, a check
  fails first and names the exact apply to run.
- A scheduled reconciliation workflow may repair a missed event. It inspects one snapshot and exits.
- Do not gate on another workflow by reading its status through `gh` or the API, even once. On a
  tag or branch push that workflow may still be running, so a single lookup races it. Call it with
  `workflow_call` and `needs`, or trigger on a validated `workflow_run`. A manually dispatched
  run, such as promoting an operator-chosen SHA, may look up a run that already completed when it
  validates the workflow, repository, SHA, and successful conclusion.
  It does not wait for convergence.

## Keep jobs inspectable

- Move a long inline `run:` script to a tracked file with tests. Inline scripts are not linted
  beyond syntax, cannot be run locally, and are reviewed as YAML strings.
- A script that developers also run locally must work on the macOS system `/bin/bash` (3.2), not
  only on the Linux runner. Avoid `mapfile`, `declare -A`, `${var,,}`, and GNU-only flags, or
  state the interpreter and require a newer one explicitly. With `set -u`, expand a possibly
  empty array as `"${arr[@]+"${arr[@]}"}"`. Never assign zsh's read-only `status` or `pipestatus`.
- A workflow that deploys or publishes a revision other than the commit GitHub lists its run under
  (for `workflow_run`, the default branch's head when it fired) sets `run-name` to the revision or
  version it ships. `run-name` reads only the `github` and `inputs` contexts, so when a job works
  that out (a release that bumps, then publishes), write it to the job summary. Otherwise a reader
  checking what shipped takes the listed commit for it.
- For diff ranges, reusable-workflow secrets, any cache step, artifact uploads, and `gh api`
  calls in a step, read [revisions, secrets, caches, and artifacts](references/revisions-secrets-caches.md).
- A public repository whose CI already fails on both a project-wide coverage floor and a
  changed-line (patch) coverage gate uses no Codecov: no upload, no `codecov.yml`, no Codecov
  statuses. A status that can go red without blocking anything is noise that hides real failures.
- Any other public repository reports test coverage to Codecov, and sets `continue-on-error: true`
  on the upload step. The upload fails for reasons the change did not cause, such as an outage or
  a rate limit, and a job that is red for that hides whether the tests passed. The tests, and any
  coverage threshold the repository checks itself, still fail the job.
- A reporter whose output is the job's only result, such as a plan comment, has no
  `continue-on-error`. It fails loudly when it cannot publish, and it is skipped on a cancelled
  run. The Codecov upload differs because the job's result is the tests; here the report is the
  result, and a swallowed failure means reviewers never saw a plan, while a cancelled run that
  still posts reports a false "Plan failed".
- Never make a Codecov status a required check. Codecov is not stable enough to gate on: during
  an outage its status goes red or never reports, and a required check that does either blocks
  every merge. Gate coverage in CI. Remove a Codecov status that is already required.
- Check out the whole tree for a job whose checks read the whole tree. A sparse checkout makes a
  repository-wide lint or graph check pass on the files it happened to fetch.
- Do not cancel in-progress runs on the default branch. A run that has started there
  finishes, so the branch always has a recent finished result; with cancellation, steady
  merges can leave it with none, and a failure cannot be traced to a commit. Cancel superseded
  runs on pull requests only. When a person asks outright for cancellation on the default
  branch, write it, and tell them this cost and the block from the baseline you would use instead.
  An operator cancelling old runs by hand while the
  account is at its concurrency limit is a different act; `github-ci-operations` owns it.

## Permissions

Declare a cloud role or API key at job level, in a job gated on a trusted context, so an
untrusted pull request never receives it. A job that calls a live provider or real cloud
resources stays out of the required gate's `needs` and has no `continue-on-error`: its red status
is the signal, and a rerun gains nothing. `test-authoring` owns what gates instead.

Never grant `actions: write` in the job-level `permissions` of a job that runs checked-out code.
That token can cancel runs, delete caches, and dispatch workflows, so any code the job executes,
including a dependency install script, can use it. Put the step that needs it in a separate job
that checks out nothing.

Bind a policy check to an immutable commit SHA, not a branch or tag name, and confirm which
inputs an untrusted pull request cannot rewrite. Read the policy from the base revision, not the
head that is being checked.

## Reject polling designs

- Do not write a sleep-and-read loop, a repeated query of a run, check, deployment, lease, or
  service, or a recursive redispatch whose purpose is to watch remote state change. Do not use a
  CLI waiter such as `gh run watch` on a run or deployment that another workflow owns.
- Do not add a fixed `sleep` before a step to let something settle. Trigger on the event that
  says it has. `ratchet-backend:event-handlers` covers the same rule for handlers and jobs.
- A timeout caps cost. It does not make polling event-driven.
- A job that outgrows its timeout is split, not given a longer one. A raised timeout hides which
  part became slow and lets the next regression through.
- If the producer cannot emit a usable event, add the bridge at the producer or provider boundary
  and let that bridge dispatch the correlated completion event.
- Bounded retries are allowed only for the same failed operation, and only when the failure is
  transient and the operation is idempotent. `review-ci-logs` says how to retry a download.
- A local process readiness check is allowed when that process runs inside the job and cannot emit
  a workflow event.
- A step may run a provider's own wait command on an operation that the step started, such as
  `aws ecs wait services-stable` after it updates the service, under the step's timeout. How
  that command waits is the provider's concern; the workflow adds no sleep or loop of its own.
- No exception allows the workflow's own code to observe remote state repeatedly.

## Validate the result

- Test accepted, rejected, duplicate, stale, and out-of-order events.
- Preserve required-check names. Prove that every terminal producer outcome causes one terminal
  consumer outcome.
- Run the local workflow checker and affected tests. Inspect the event graph for credentials
  crossing an untrusted boundary, a missing correlation field, and any remaining polling path.
