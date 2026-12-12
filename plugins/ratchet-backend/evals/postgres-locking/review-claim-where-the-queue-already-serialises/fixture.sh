#!/usr/bin/env bash
# Builds a synthetic repository: the base on main, then the change on a branch.
set -euo pipefail

commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message "$1"; }

git init --quiet --initial-branch=main
mkdir -p src

cat > src/queue.ts <<'EOF_FILE'
export type Job = { name: string; exportId: string }

/** One worker process runs this queue, one job at a time. */
export const EXPORT_WORKER_CONCURRENCY = 1

/** One job per export: adding an export that is already queued or running is ignored. */
export async function enqueueExport(
  queue: { add(name: string, job: Job, opts: { jobId: string }): Promise<void> },
  exportId: string,
): Promise<void> {
  await queue.add('export', { name: 'export', exportId }, { jobId: `export:${exportId}` })
}
EOF_FILE

cat > src/triggers.ts <<'EOF_FILE'
import { enqueueExport } from './queue.ts'

type Queue = Parameters<typeof enqueueExport>[0]

/** Nightly schedule: enqueues every pending export. */
export async function nightly(queue: Queue, pending: readonly string[]): Promise<void> {
  for (const exportId of pending) await enqueueExport(queue, exportId)
}

/** The "export now" button: enqueues one export on request. */
export async function exportNow(queue: Queue, exportId: string): Promise<void> {
  await enqueueExport(queue, exportId)
}
EOF_FILE

cat > src/worker.ts <<'EOF_FILE'
import type { Job } from './queue.ts'

export type Store = {
  send(exportId: string): Promise<void>
}

export async function runExport(store: Store, job: Job): Promise<void> {
  await store.send(job.exportId)
}
EOF_FILE

git add --all
commit 'Initial commit'
git checkout --quiet -b fix/claim-export

cat > src/worker.ts <<'EOF_FILE'
import type { Job } from './queue.ts'

export type Store = {
  /** UPDATE exports SET state = 'running' WHERE id = $1 AND state = 'pending'; true when a row changed. */
  claim(exportId: string): Promise<boolean>
  send(exportId: string): Promise<void>
}

export async function runExport(store: Store, job: Job): Promise<void> {
  if (!(await store.claim(job.exportId))) return
  await store.send(job.exportId)
}
EOF_FILE

git add --all
commit 'Claim an export with a conditional update before running it'
