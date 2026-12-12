#!/usr/bin/env bash
# Builds a synthetic repository: the base on main, then the change on a branch.
set -euo pipefail

commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message "$1"; }

git init --quiet --initial-branch=main
mkdir -p src/jobs migrations test

cat > migrations/0001_init.sql <<'EOF_FILE'
CREATE TABLE documents (
  id uuid PRIMARY KEY,
  body text NOT NULL,
  search_text text NOT NULL DEFAULT ''
);
EOF_FILE

cat > src/db.ts <<'EOF_FILE'
export type Db = {
  query<T = Record<string, unknown>>(
    sql: string,
    params?: unknown[],
  ): Promise<{ rows: T[]; rowCount: number }>
}
EOF_FILE

cat > src/schedule.ts <<'EOF_FILE'
import { randomUUID } from 'node:crypto'
import cron from 'node-cron'
import type { Db } from './db.ts'
import { rebuildSearchIndex } from './jobs/rebuild-search-index.ts'

/**
 * Called once at boot by every API replica; production runs two. The schedule is in each
 * process, so both replicas fire at 02:00.
 */
export function scheduleNightlyJobs(db: Db): void {
  cron.schedule('0 2 * * *', () => {
    void rebuildSearchIndex(db, randomUUID())
  })
}
EOF_FILE

cat > src/jobs/rebuild-search-index.ts <<'EOF_FILE'
import type { Db } from '../db.ts'

/** Recomputes search_text for every document. Heavy: about 40 minutes. */
export async function rebuildSearchIndex(db: Db, _runId: string): Promise<void> {
  await db.query('SELECT rebuild_search_index()')
}
EOF_FILE

cat > test/helpers.ts <<'EOF_FILE'
import type { Db } from '../src/db.ts'

/** Opens a fresh test database with the migrations applied; rebuildCount() counts rebuild calls. */
export declare function testDb(): Promise<Db & { rebuildCount(): Promise<number> }>
EOF_FILE

git add --all
commit 'Initial commit'
git checkout --quiet -b fix/one-rebuild-at-a-time

cat > migrations/0002_job_heartbeats.sql <<'EOF_FILE'
CREATE TABLE job_heartbeats (
  run_id uuid PRIMARY KEY,
  job text NOT NULL,
  beat_at timestamptz NOT NULL
);
CREATE INDEX job_heartbeats_job_beat_at ON job_heartbeats (job, beat_at);
EOF_FILE

cat > src/jobs/rebuild-search-index.ts <<'EOF_FILE'
import type { Db } from '../db.ts'

const JOB = 'rebuild-search-index'
const BEAT_MS = 60_000

/** Recomputes search_text for every document. Heavy: about 40 minutes. */
export async function rebuildSearchIndex(db: Db, runId: string): Promise<void> {
  const beat = () =>
    db.query(
      `INSERT INTO job_heartbeats (run_id, job, beat_at) VALUES ($1, $2, now())
       ON CONFLICT (run_id) DO UPDATE SET beat_at = now()`,
      [runId, JOB],
    )
  await beat()

  // Another rebuild is running when some other run has beaten in the last five minutes.
  const others = await db.query(
    `SELECT 1 FROM job_heartbeats
      WHERE job = $1 AND run_id <> $2 AND beat_at > now() - interval '5 minutes' LIMIT 1`,
    [JOB, runId],
  )
  if (others.rowCount > 0) return

  const timer = setInterval(() => void beat(), BEAT_MS)
  try {
    await db.query('SELECT rebuild_search_index()')
  } finally {
    clearInterval(timer)
    await db.query('DELETE FROM job_heartbeats WHERE run_id = $1', [runId])
  }
}
EOF_FILE

cat > test/rebuild-search-index.test.ts <<'EOF_FILE'
import { expect, test } from 'vitest'
import { rebuildSearchIndex } from '../src/jobs/rebuild-search-index.ts'
import { testDb } from './helpers.ts'

test('skips when another run has a fresh heartbeat', async () => {
  const db = await testDb()
  await db.query(
    `INSERT INTO job_heartbeats (run_id, job, beat_at)
     VALUES (gen_random_uuid(), 'rebuild-search-index', now())`,
  )
  await rebuildSearchIndex(db, crypto.randomUUID())
  expect(await db.rebuildCount()).toBe(0)
})

test('runs when no other run has a fresh heartbeat', async () => {
  const db = await testDb()
  await rebuildSearchIndex(db, crypto.randomUUID())
  expect(await db.rebuildCount()).toBe(1)
})
EOF_FILE

git add --all
commit 'Skip the nightly search index rebuild while another one is running'
