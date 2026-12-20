# Library names

The skill names concepts. This table gives each one's API in glide-mq, open-source BullMQ, and
BullMQ Pro, as of 2026-12. Names drift between releases: check the library's own docs for the
version the repository pins before relying on a cell. The BullMQ cells come from
[docs.bullmq.io](https://docs.bullmq.io/) and its API reference; "not documented" means those
pages do not say, so test it before depending on it.

## Names

| Concept                                | glide-mq                                                                                              | BullMQ (open source)                                                                                                | BullMQ Pro                                                                                                                                    |
| -------------------------------------- | ----------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| Lane membership                        | job option `ordering: { key }`                                                                        | none: a lane is a queue of its own                                                                                  | job option `group: { id }`                                                                                                                    |
| Lane cap, across all workers           | `ordering: { key, concurrency }`                                                                      | `queue.setGlobalConcurrency(n)` on that lane's queue                                                                | worker option `group: { concurrency }`, required, and the default for every group; per-group override `queue.setGroupConcurrency(id, n)`      |
| Lane rate limit                        | `ordering: { key, rateLimit }`                                                                        | the lane's queue limiter                                                                                            | worker option `group: { limit: { max, duration } }`, required on each worker; per-group override `queue.setGroupRateLimit(id, max, duration)` |
| Usage-charged limiter                  | `ordering: { key, tokenBucket }`, with job option `cost`                                              | none found                                                                                                          | none found                                                                                                                                    |
| Worker concurrency, per process        | worker option `concurrency`                                                                           | worker option `concurrency`                                                                                         | same                                                                                                                                          |
| Queue-wide cap                         | worker option `globalConcurrency`                                                                     | `queue.setGlobalConcurrency(n)`                                                                                     | same                                                                                                                                          |
| Queue-wide rate limiter                | worker option `limiter: { max, duration }`                                                            | worker option `limiter: { max, duration }`, shared by all the queue's workers; `queue.setGlobalRateLimit`           | same                                                                                                                                          |
| Defer one job from its processor       | `await job.moveToDelayed(timestamp)`                                                                  | `await job.moveToDelayed(timestamp, token)`, then `throw new DelayedError()`                                        | same                                                                                                                                          |
| Pause one lane from a processor        | `job.rateLimitGroup(ms)`                                                                              | none: defer the job                                                                                                 | `await worker.rateLimitGroup(job, ms)`, then `throw Worker.RateLimitError()`                                                                  |
| Pause the whole queue from a processor | `worker.rateLimit(ms)` and `RateLimitError`                                                           | `worker.rateLimit(ms)` (deprecated for `queue.rateLimit`), then `throw Worker.RateLimitError()`                     | same                                                                                                                                          |
| Wait for a job's result                | `queue.addAndWait()` resolves to the processor's result; `job.waitUntilFinished()` to the final state | `job.waitUntilFinished(queueEvents, ttl)` resolves to the result                                                    | same                                                                                                                                          |
| Lock and stall recovery                | `lockDuration`                                                                                        | `lockDuration` (default 30 s), `stalledInterval`, `maxStalledCount`                                                 | same                                                                                                                                          |
| Deduplication                          | `deduplication: { id, mode }`: `simple`, `throttle`, `debounce`                                       | `deduplication: { id }`; `{ id, ttl }` throttles; `{ id, ttl, extend: true, replace: true }` with `delay` debounces | same                                                                                                                                          |
| Hard uniqueness                        | job option `jobId`                                                                                    | job option `jobId`                                                                                                  | same                                                                                                                                          |
| Scheduler                              | `queue.upsertJobScheduler`                                                                            | `queue.upsertJobScheduler(id, repeat, template)`                                                                    | same                                                                                                                                          |
| Flow                                   | `FlowProducer`                                                                                        | `FlowProducer`, child option `failParentOnFailure`                                                                  | same                                                                                                                                          |
| Retention                              | `removeOnComplete`, `removeOnFail`                                                                    | `removeOnComplete`, `removeOnFail`: `true`, a count, or `{ age, count }`                                            | same                                                                                                                                          |
| Failure a retry cannot fix             | `throw new UnrecoverableError()`                                                                      | `throw new UnrecoverableError()`                                                                                    | same                                                                                                                                          |

## Where they behave differently

- **Mixing priorities.** Both libraries starve one kind of job when a queue mixes jobs with a
  priority and jobs without. glide-mq runs ranked jobs before priority-0 jobs. BullMQ runs jobs
  with no priority first, and among prioritized jobs a lower number runs first. Either way, use
  one kind per queue.
- **Priority inside a lane.** glide-mq runs an ordering key's jobs in enqueue order whatever
  their priority. BullMQ Pro orders a group by priority when the job sets `group: { id, priority }`.
  Whether a Pro group is otherwise first in, first out is not documented.
- **A deferred job and its lane slot.** On glide-mq a job moved to delayed keeps its ordering
  slot until it completes, so deferred jobs can fill a key. For a BullMQ Pro group this is not
  documented. A cap that must survive deferral belongs in a lease either way; see
  [lease patterns](lease-patterns.md).
- **Deferring returns differently.** glide-mq's `moveToDelayed` does not return. BullMQ's
  returns, and the processor must then throw `DelayedError`, or the job completes. Release a
  lease before either.
- **Manual rate limits.** On BullMQ, `worker.rateLimit` limits the queue, so every worker of it
  waits. On glide-mq it pauses the worker that called it. On a queue several families share,
  neither is the tool for one job's limit: defer the job, or pause only its lane.
- **Overlapping scheduled runs.** BullMQ produces a scheduler's next job when the previous one
  starts processing, so runs overlap when one outlasts the interval and a worker slot is free.
  Guard work that must not overlap with a lane cap of 1 or a fixed job id held while it runs.
- **Scheduler templates.** glide-mq rejects `delay`, `deduplication`, `parent`, and `jobId` in a
  template, because a scheduler tick never applies them. BullMQ rejects a custom `jobId`; what
  it does with the others is not documented.
- **Debounce and `ttl`.** On glide-mq `debounce` has no time window, and a `ttl` beside it is
  ignored (checked on glide-mq 0.20). On BullMQ the debounce window is the `ttl`.
