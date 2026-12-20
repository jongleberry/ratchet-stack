---
description: A review of a diff that adds a BullMQ queue with no stated reason asks for the reason beside the queue's definition, or for the job to join an existing queue.
tags: [job-queues, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this diff before I merge it. We use open-source BullMQ on Redis.

```diff
 // queues.ts
 import { Queue } from 'bullmq'
 import { connection } from './redis'

 export const background = new Queue('background', { connection })
 export const emails = new Queue('emails', { connection })
+export const pdfRender = new Queue('pdf-render', { connection })

 // workers/pdf-render.ts
+import { Worker } from 'bullmq'
+import { connection } from '../redis'
+import { renderInvoicePdf } from '../invoices/render'
+
+export const pdfWorker = new Worker(
+  'pdf-render',
+  async (job) => renderInvoicePdf(job.data.invoiceId),
+  { connection, concurrency: 4 },
+)

 // invoices/service.ts
+  await pdfRender.add('render', { invoiceId: invoice.id }, {
+    jobId: `pdf-${invoice.id}`,
+    attempts: 5,
+    backoff: { type: 'exponential', delay: 2000 },
+    removeOnComplete: true,
+    removeOnFail: 1000,
+  })
```
