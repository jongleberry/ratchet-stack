# Workflow baseline

Check these before editing any workflow or composite action. A stricter repository rule wins.

## Triggers and required checks

- Use `pull_request` for pull-request workflows, labeling included. Skip forks only in a job that
  writes to the pull request, such as a labeler or commenter
  (`if: github.event.pull_request.head.repo.full_name == github.repository`), because their token
  is read-only. Never skip a required test or validation job for forks; a skipped required check
  counts as passing. Use `pull_request_target` only when a workflow must write to fork pull
  requests, and then never check out or run their code. Since December 2, 2026, GitHub blocks it
  by default in affected public repositories, so first allow the specific workflow file in an
  applicable Actions event policy.
- A privileged workflow must not check out or execute untrusted pull-request content.
- Do not subscribe a pull-request CI workflow to `ready_for_review` or `converted_to_draft` unless
  a job changes what it does on that transition. Each of those starts another run for the same
  head, and `cancel-in-progress: true` then replaces checks that already passed.
- Do not put a `branches` or `branches-ignore` filter on the `pull_request` trigger of a workflow
  that must run on stacked pull requests. The filter matches the pull request's base branch, so
  `branches: [main]` skips every pull request whose base is another pull request's branch, and
  the layers above the bottom get no CI. After changing a trigger on the default branch, rebase
  open stacks so their branches carry the new workflow file.
- A required check is a real job that runs or aggregates the work it reports.
- A workflow-level `paths` filter that skips the whole workflow leaves its required check pending.
  Select the area inside a job, and let a gate job named for the check always run and pass when the
  area is skipped.
- Workflow code must not create check runs or commit statuses to synthesize a required context or
  copy another workflow's conclusion. An external CI or analysis service may report its own result.

## Concurrency and timeouts

- Serialize runs for the same pull request or branch with one stable concurrency group. Keep the
  pull-request number or the ref in the group.
- Set `cancel-in-progress: true` for pull requests and `false` on the default branch. When one
  workflow handles both events, make it conditional:

  ```yaml
  concurrency:
    group: ${{ github.workflow }}-${{ github.event.pull_request.number || github.ref }}
    cancel-in-progress: ${{ github.event_name == 'pull_request' }}
  ```

- A reusable workflow (`on: workflow_call`) declares no top-level `concurrency` keyed on the
  `github` context; one level owns the group, not both. The `github` context in a called workflow
  is the caller's, so `github.workflow` there is the caller's name, and a group built from it is
  the same string in both. GitHub documents that a called workflow whose concurrency group equals
  its caller's, with `cancel-in-progress: true`, cancels the caller. Pick the level by what the
  group protects:
  - Runs of one caller, such as CI for a pull request: the caller owns the group, with a literal
    prefix of its own.
  - State several workflows change, such as a deploy to one environment: every run that changes
    it shares one group named for the target, such as `deploy-production`, whichever caller or
    ref started it (see [destructive workflows](destructive-workflows.md)). Either every caller
    uses that group, or only the reusable workflow does, keyed on a literal plus its environment
    input.
- On the default branch a run that has started always finishes, and one newer run waits
  behind it. A run that arrives while one is already waiting replaces it, so in a burst of
  merges the newest commit is tested and some in between are not.
- Whether every commit is tested depends on the merge queue:
  - With a merge queue, every commit is tested before it lands. That is the queue's job; run
    the workflow on `merge_group` as well.
  - Without one, a pull request can merge on a passing run that was not on the tip of the
    default branch, and break it. That risk is accepted. Some repositories, such as personal
    ones, cannot use a merge queue. Requiring branches to be up to date before merging closes
    the gap, but every merge then sends each open pull request through CI again, which slows
    merging a great deal.
- Where there is no merge queue and CI is expensive, split CI into workflows by area, each
  with its own group, so a burst of merges skips runs area by area. Then have an agent watch
  the default branch and fix failures and flakes as they appear, for example with
  `hook-harness`.
- Give every concrete job `timeout-minutes` of at most 30. A job that calls a reusable workflow
  with `uses:` cannot take `timeout-minutes`; set it on each job inside the called workflow.
- If the work cannot finish inside that bound, split it into phases joined by events. Keep a
  required check's name with a small fan-in job when the split would otherwise change it.
- When a job hits its `timeout-minutes`, look at its step times first, against an earlier passing
  run. The limit and the job's target duration are two numbers: the target is how long the
  repository wants a job to take (10 minutes when it does not say), and the limit only stops a
  stuck run.
  - A step became much slower: fix that step. A raised limit would hide it.
  - The job is healthy and finishes within the target: its limit is too tight. Raise the limit, up
    to the target. Do not split the job, since each part would repeat the setup.
  - The healthy job would pass the target: cut its work or shard it, as
    [job sizing](job-sizing.md) says. Do not raise the limit past the target.
  - The job runs one long operation that cannot be split, such as a rebuild: the target does not
    apply. Size the limit from that operation's budget, as below.
- Keep `timeout-minutes` below any hard limit of the runner, so the job's own cancellation fires
  first and `always()` or `cancelled()` cleanup steps still run.
- Give each long-running, network-bound, or waiting step its own `timeout-minutes`. Bound each
  network call, such as `curl --connect-timeout 5 --max-time 30`.
- Derive a step or job timeout from the budget of the longest operation it legitimately runs,
  such as a rebuild, a task, or a provider's wait command on an operation the step started (see
  "Reject polling designs" in `SKILL.md`), plus its cleanup. Never set it
  shorter, and add a test that checks it, such as one that fails when the step's
  `timeout-minutes` is below the script's own deadline plus its cleanup. An outer cap that is shorter kills a
  legitimate operation before the code that handles its own timeout runs, so recovery never
  starts.
- Give every CLI or API call its own timeout, inside the step's budget, and make its error name
  the call. A stuck call then fails as "`aws ecs run-task` timed out after 600s", not as a silent
  job cap; a per-call timeout longer than the step's leaves the step cap to kill it silently.
- Size each step for its own work. A job's timeout covers the sum of its sequential steps,
  setup and cleanup included: 5 minutes of setup, a 20-minute rebuild and 3 minutes of cleanup
  need at least 28.
- If that summed budget passes the 30-minute bound, split the job as above. Do not raise the
  bound.

## Dependency containers

- Run a job's dependency containers (a database, cache, or queue) as `services:`, not as a
  `docker pull` and `docker run` step. The runner pulls and retries a service container, and the
  job waits for it, so the repository does not own the pull's reliability. A hung pull in a step
  fails or stalls the job, and in a merge queue it ejects unrelated pull requests.
- Put readiness in `options: --health-cmd ... --health-interval ... --health-retries ...`. Put
  post-start configuration in a short step, such as
  `docker exec ${{ job.services.cache.id }} redis-cli config set ...`.

  ```yaml
  services:
    cache:
      image: redis:7@sha256:<digest> # pinned by digest, as revisions-secrets-caches.md says
      ports: ['127.0.0.1:6379:6379'] # loopback only: the job reaches it, nothing else on the network does
      options: --health-cmd "redis-cli ping" --health-interval 5s --health-retries 10
  ```

  Steps on the runner then connect to `redis://127.0.0.1:6379`. A job that sets `container:`
  reaches the service by its name instead (`redis://cache:6379`) and needs no `ports:`, so nothing
  is published on the host. Use that on a self-hosted runner that runs several jobs at once, where
  a fixed host port collides and a published port is open to the runner's network. Its steps run
  in the job image, which may have no Docker CLI, so run post-start configuration against the
  service's name (`redis-cli -h cache config set ...`) instead of `docker exec`.

- A hand-rolled pull or run step needs a reason `services:` cannot meet, stated in a comment on the
  step. Server arguments and a startup override are not such a reason: pass them with the
  service's `command` and `entrypoint`. A valid reason is a container that must start after a step
  produces its data.
- These are not reasons either. Teardown log volume: the runner prints each service's logs when
  the job ends, and ordinary output of a few kilobytes is accepted. A rotating log driver, such as
  `options: --log-driver json-file --log-opt max-size=1m --log-opt max-file=1`, bounds only a
  service that logs megabytes; a log under its cap still prints whole. `--log-driver none` keeps
  nothing to read when a job fails. Custom timeouts or retries around the pull: the runner
  already retries it.
- In a review, a new `docker pull` or `docker run` for a dependency in a step is a finding unless
  that comment is present.
- Out of scope: a container that is the system under test, such as a built image in a smoke
  test, and a runner without service-container support, such as a non-Linux one.

## Runners

- Prefer hosted runners, and the smallest one the job fits, such as `ubuntu-slim` for a short job
  that needs no Docker daemon.
- Check out with `persist-credentials: false` unless a later step must push with that token.
- A hosted runner starts clean. Do not add workspace cleanup steps for it.
- A check that compares with a base revision fails when the base is unavailable; it does not fall
  back to the current tree.

## Pinning

- Pin every external `uses:` reference to a full 40-character commit SHA followed by a version
  comment, such as `# v4.2.0`, so a dependency bot can update both.
- Take the SHA of the commit, not of an annotated tag's own object. `git ls-remote` lists an
  annotated tag twice, as `refs/tags/v4.2.0` (the tag object) and `refs/tags/v4.2.0^{}` (the
  commit it points to). Ask for the full ref names and compare them exactly, since a pattern
  also matches a nested tag with the same last part:
  `git ls-remote --tags https://github.com/OWNER/REPO 'refs/tags/v4.2.0' 'refs/tags/v4.2.0^{}'`.
  Use the `refs/tags/v4.2.0^{}` line when it is there, else `refs/tags/v4.2.0` (a lightweight
  tag), and stop if neither is. In a clone, `git rev-parse 'refs/tags/v4.2.0^{commit}'` does the
  same.
- Pin a `docker://` action to an `@sha256:` digest.
- A test or fixture must not assert an action's exact SHA or version. Assert the action's identity
  and the SHA shape, or read the ref from the workflow under test. Asserting an exact revision in
  `with.ref` is fine when exact-head checkout is a security invariant.

## Shell in `run:`

- A comment line after a trailing `\` ends the command, so the next line runs on its own:

  ```yaml
  run: |
    echo a \
      # note
      b          # runs `b` as a command: "b: command not found"
  ```

  Put the comment above the command, not inside the continued line.

- In a one-line plain scalar, YAML reads ` #` as the start of a comment, so
  `run: echo hi #x` runs `echo hi`. Use a `|` block when the command holds ` #`.

## Editing

1. Name the trusted inputs, the untrusted inputs, and every credential boundary.
2. Give each job the least permissions it needs. Keep untrusted pull-request content out of shell
   interpolation, privileged tokens, and steps that can write.
3. Run the workflow checker and the affected tests. Update CI docs when behavior changes.
4. Review the diff for privilege escalation, secret exposure, unsafe quoting, and paths that can
   never run.
5. A change to a composite action or a reusable workflow changes every job that uses it, and those
   jobs are usually outside the diff. Find each caller (search the workflows for its `uses:`) and
   check that each one has what a new step needs: its tool set up (`setup-node`, a container that
   has it), the permission, and the secret. A job that lacks one fails only when it next runs.
