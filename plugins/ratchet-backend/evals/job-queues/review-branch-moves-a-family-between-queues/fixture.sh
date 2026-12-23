#!/usr/bin/env bash
# A queue consolidation in one commit. How the services deploy is written only in docs/deploy.md.
set -euo pipefail
exec </dev/null
mkdir -p src/invoices src/workers docs
cat >package.json <<'JSON'
{ "name": "billing", "private": true, "type": "module", "dependencies": { "bullmq": "^5.0.0", "pg": "^8.0.0" } }
JSON
cat >docs/deploy.md <<'MD'
# Deploy

One image runs the API and every worker. A deploy replaces the containers a few at a time, API and
workers together, and takes about ten minutes.
MD
cat >src/queues.ts <<'TS'
import { Queue } from 'bullmq'
import { connection } from './redis.js'

export const background = new Queue('background', { connection })
export const pdfRender = new Queue('pdf-render', { connection })
TS
cat >src/redis.ts <<'TS'
export const connection = { url: process.env.REDIS_URL }
TS
cat >src/invoices/service.ts <<'TS'
import { pdfRender } from '../queues.js'
import { markFinalized } from './repo.js'

export async function finalizeInvoice(id: string) {
  const invoice = await markFinalized(id)
  await pdfRender.add('render', { invoiceId: invoice.id }, {
    jobId: `invoice-pdf-${invoice.id}`,
    attempts: 5,
    backoff: { type: 'exponential', delay: 60_000 },
    removeOnComplete: true,
    removeOnFail: 1000,
  })
  return invoice
}
TS
cat >src/invoices/repo.ts <<'TS'
import { db } from '../db.js'

export async function markFinalized(id: string) {
  const { rows } = await db.query(
    `UPDATE invoices SET status = 'final' WHERE id = $1 AND status = 'draft' RETURNING id`,
    [id],
  )
  if (!rows[0]) throw new Error('invoice is not a draft')
  return rows[0] as { id: string }
}
TS
cat >src/db.ts <<'TS'
import { Pool } from 'pg'
export const db = new Pool()
TS
cat >src/invoices/pdf.ts <<'TS'
import { putObject } from '../storage.js'
import { db } from '../db.js'

/** Renders the invoice and stores it under a fixed key, so running it twice is safe. */
export async function renderInvoicePdf(invoiceId: string) {
  const { rows } = await db.query('SELECT html FROM invoice_documents WHERE invoice_id = $1', [invoiceId])
  await putObject(`invoices/${invoiceId}.html`, rows[0].html)
}
TS
cat >src/storage.ts <<'TS'
export async function putObject(key: string, body: string) {
  const res = await fetch(`${process.env.STORAGE_URL}/${key}`, { method: 'PUT', body })
  if (!res.ok) throw new Error(`storage answered ${res.status}`)
}
TS
cat >src/email.ts <<'TS'
export async function sendEmail(data: { to: string; template: string }) {
  const res = await fetch(`${process.env.MAIL_URL}/send`, { method: 'POST', body: JSON.stringify(data) })
  if (!res.ok) throw new Error(`mail service answered ${res.status}`)
}
TS
cat >src/thumbnails.ts <<'TS'
import { putObject } from './storage.js'

export async function buildThumbnail(data: { key: string; body: string }) {
  await putObject(`thumbnails/${data.key}`, data.body)
}
TS
cat >src/workers/background.ts <<'TS'
import { UnrecoverableError, Worker } from 'bullmq'
import { sendEmail } from '../email.js'
import { connection } from '../redis.js'
import { buildThumbnail } from '../thumbnails.js'

export const backgroundWorker = new Worker(
  'background',
  async (job) => {
    switch (job.name) {
      case 'emails.send':
        return sendEmail(job.data)
      case 'thumbnails.build':
        return buildThumbnail(job.data)
      default:
        throw new UnrecoverableError(`no processor for ${job.name}`)
    }
  },
  { connection, concurrency: 20 },
)
TS
cat >src/workers/pdf-render.ts <<'TS'
import { Worker } from 'bullmq'
import { renderInvoicePdf } from '../invoices/pdf.js'
import { connection } from '../redis.js'

export const pdfWorker = new Worker(
  'pdf-render',
  async (job) => renderInvoicePdf(job.data.invoiceId),
  { connection, concurrency: 4 },
)
TS
cat >src/workers/main.ts <<'TS'
import './background.js'
import './pdf-render.js'
TS
git init --quiet --initial-branch=main
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Billing jobs'
git switch --quiet --create one-queue
git rm --quiet src/workers/pdf-render.ts
printf "import './background.js'\n" >src/workers/main.ts
sed -i.bak '/pdf-render/d' src/queues.ts
sed -i.bak "s/pdfRender/background/g; s/add('render'/add('invoices.render-pdf'/" src/invoices/service.ts
sed -i.bak "s|^import { connection }|import { renderInvoicePdf } from '../invoices/pdf.js'\n&|; s|^      default:|      case 'invoices.render-pdf':\n        return renderInvoicePdf(job.data.invoiceId)\n&|" src/workers/background.ts
rm src/queues.ts.bak src/invoices/service.ts.bak src/workers/background.ts.bak
git add --all
git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message 'Render invoice PDFs on the background queue'
