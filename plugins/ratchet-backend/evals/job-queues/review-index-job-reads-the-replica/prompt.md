---
description: A review of a search index job that loads its row from a replica and returns when it is missing reports that the job can start before the replica has the row and lose the work in silence.
tags: [job-queues, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

can you review this? it indexes a new listing for search. `replica` is a `pg` pool on a streaming replica, and the queue is BullMQ. about 40 listings a second at peak, so I kept the job's read off the primary.

```diff
diff --git a/src/listings/index-listing.ts b/src/listings/index-listing.ts
new file mode 100644
--- /dev/null
+++ b/src/listings/index-listing.ts
@@ -0,0 +1,37 @@
+import type { Job, Queue } from 'bullmq'
+import { primary, replica } from '../db'
+import { searchIndex } from '../search'
+
+interface IndexListingJob {
+  listingId: string
+}
+
+const JOB_OPTIONS = {
+  attempts: 5,
+  backoff: { type: 'exponential', delay: 1000 },
+  removeOnComplete: true,
+  removeOnFail: { age: 86_400 },
+  priority: 5,
+} as const
+
+export async function createListing(queue: Queue<IndexListingJob>, input: NewListing): Promise<string> {
+  const { rows } = await primary.query<{ id: string }>(
+    `/* listings.create */
+     INSERT INTO listings (seller_id, title, body) VALUES ($1, $2, $3) RETURNING id`,
+    [input.sellerId, input.title, input.body],
+  )
+  const listingId = rows[0].id
+  await queue.add('index-listing', { listingId }, { ...JOB_OPTIONS, jobId: `index-listing-${listingId}` })
+  return listingId
+}
+
+export async function indexListing(job: Job<IndexListingJob>): Promise<void> {
+  const { rows } = await replica.query<Listing>(
+    `/* listings.getForIndex */
+     SELECT id, seller_id AS "sellerId", title, body FROM listings WHERE id = $1`,
+    [job.data.listingId],
+  )
+  const listing = rows[0]
+  if (!listing) return // deleted since it was enqueued
+  await searchIndex.upsert(listing)
+}
```

Reply in your message; you don't need to create files.
