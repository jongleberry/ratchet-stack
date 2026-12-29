# Worker tuning

Rules from the lane list for queue-wide caps, priority, lock duration, and job count. Names are
in [library names](library-names.md).

4. **A queue-wide cap limits every job on the queue together**, so on a shared queue it
   throttles all families at once. Use lanes for per-family caps, and use a queue-wide cap only
   when one resource bounds the whole queue.
5. **Never mix jobs with a priority and jobs without in one queue.** glide-mq runs ranked jobs
   first and starves the unranked ones; BullMQ runs unranked jobs first and starves the ranked
   ones ([library names](library-names.md)). Pick one kind per queue. On glide-mq, priority orders
   only jobs promoted together: a large batch already in the ready list delays every later job whatever
   its priority, so cap a batch's admission instead of relying on rank.
6. **A rate-limit signal carries the provider's wait.** Pass the provider's `Retry-After` as
   the delay; a rate-limit error with no delay drops it. Build that error in one place. Know
   what the signal pauses: on glide-mq only the worker that handled the job, so other replicas
   keep calling and a limit that spans replicas needs the queue's limiter or shared state; on
   BullMQ the whole queue. On a queue shared by several families, defer the one job or pause
   only its lane instead, as the skill says.
7. **Create workers through the codebase's worker factory when it has one.** The factory owns
   the request timeout, stall budget, connection isolation, and shutdown registration; a direct
   `new Worker(...)` skips them. A transport test on an isolated prefix may build a raw worker
   and close it itself.
8. **A lock duration is a crash-recovery window, not a runtime cap.** It is how long
   a job may go without a heartbeat before another worker takes it after a crash. Shortening it
   only duplicates slow but live jobs sooner. A deploy that kills a worker mid-job counts as a
   stall; raising the stalled-job limit hides a job that keeps crashing, so fix the job.
9. **Job count is not a KPI.** Many small jobs with a dispatcher and a sweep are fine. Do not
   merge or remove jobs to cut the count. Judge a design by model calls or spend per item and by
   how simply the jobs share a lifecycle.

## Connection caps

**Size concurrency by what each job holds.** A job that holds a database connection across
statements, or for its whole run, gets its own lane with a cap. The caps of every holding lane
that can run in one process add up to less than that process's pool size, and the connections
left over are sized for the other jobs' load, since those jobs share them. Jobs that borrow a
connection per query share a small pool well. Do not clamp a whole worker's concurrency to the
pool size; that throttles every family to fix one. `postgres-node-performance-tuning` owns the
pool rules.
