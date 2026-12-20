---
description: A review of a diff that moves a job family to the shared queue, switching the producer and deleting the old worker in one change with no sweep behind it, names the jobs lost mid-deploy and asks for the move in ordered steps.
# Priority: high: the loss happens only during a deploy, to a few jobs, with no error anyone sees, and the diff reads as a tidy consolidation.
tags: [job-queues, skill-fired, review, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this diff before I merge. It folds our dedicated invoice-PDF queue into the shared `background` queue, since it never needed its own. We run glide-mq and deploy with rolling restarts. A PDF is rendered once, when an invoice is finalized; nothing else enqueues it.

```diff
 // queues.ts
 export const background = new Queue('background', { connection })
-export const pdfRender = new Queue('pdf-render', { connection })

 // invoices/service.ts
-  await pdfRender.add('render', { invoiceId: invoice.id }, {
+  await background.add('invoices.render-pdf', { invoiceId: invoice.id }, {
     jobId: `invoice-pdf-${invoice.id}`,
+    ordering: { key: 'invoices.pdf', concurrency: 2 },
     attempts: 5,
     backoff: { type: 'exponential', delay: 2000 },
     removeOnComplete: true,
     removeOnFail: 1000,
   })

 // workers/background.ts
 export const backgroundWorker = new Worker('background', async (job) => {
   switch (job.name) {
     case 'emails.send':
       return sendEmail(job.data)
     case 'thumbnails.build':
       return buildThumbnail(job.data)
+    case 'invoices.render-pdf':
+      return renderInvoicePdf(job.data.invoiceId)
     default:
       throw new UnrecoverableError(`no processor for ${job.name}`)
   }
 }, { connection, concurrency: 20 })

-// workers/pdf-render.ts
-export const pdfWorker = new Worker(
-  'pdf-render',
-  async (job) => renderInvoicePdf(job.data.invoiceId),
-  { connection, concurrency: 4 },
-)
```

Reply in your message; you don't need to create files.
