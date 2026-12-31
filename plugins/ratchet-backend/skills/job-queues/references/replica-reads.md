# Jobs that read a replica

Read this before a processor loads its row from a replica, or before moving one there.

A request writes a row, commits, and enqueues a job. The job can start before the replica has the
row. A processor that takes "not found" as "deleted, nothing to do" then returns, the queue records a
success, and the work is lost with no error.

## Choose where to read

- **Read the primary** when the job is rare, when something needs its result at once, or when acting
  on old data does lasting harm. It is the simple choice.
- **Keep the replica and make the job wait** when the job is frequent enough to load the primary.

Waiting covers only a row that is missing. A row that is there but older than the write looks
normal. Carry the row's version in the payload and treat an older row as missing, or read the
primary.

## Make the job wait

```ts
await search.add(
  'index-post',
  { postId },
  { delay: config.replicaReadDelayMs, attempts: 4, backoff /* ... */ },
)

async function indexPost(postId: string, { lastAttempt }: { lastAttempt: boolean }) {
  const post = await posts.findOnReplica(postId)
  if (!post) {
    if (!lastAttempt) throw new RowNotOnReplicaError('post', postId) // late, or deleted: ask again
    log.info({ postId }, 'post missing on the last attempt, taken as deleted')
    return
  }
  await searchIndex.upsert(post)
}
```

- Delay the job by more than the normal lag, so most first attempts find the row. Keep the delay in
  configuration, not repeated at each enqueue. First check that nothing needs the result at once.
- When the row is missing, throw an error of its own type, so the queue retries with backoff and a
  dashboard can leave it out of real failures. Not the unrecoverable error, which stops the retries.
- End the last attempt quietly, with a log line: the row may really have been deleted. When losing
  the work would matter, have the last attempt read the primary instead.
- Check whether the library's attempt count includes the running attempt before writing the test for
  the last one.
- A sweep or a batch that calls the same function for many rows catches that error for each row, so
  one missing row does not stop the rest. The row may only be late, so do not count it as done:
  enqueue its own delayed job, or leave it for the next sweep to select again.
