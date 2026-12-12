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

cat > migrations/0002_job_claims.sql <<'EOF_FILE'
CREATE TABLE job_claims (
  job text PRIMARY KEY,
  run_id uuid,
  claimed_at timestamptz
);
INSERT INTO job_claims (job) VALUES ('rebuild-search-index');
EOF_FILE

cat > src/jobs/rebuild-search-index.ts <<'EOF_FILE'
import type { Db } from '../db.ts'

const JOB = 'rebuild-search-index'

/** Recomputes search_text for every document. Heavy: about 40 minutes. */
export async function rebuildSearchIndex(db: Db, runId: string): Promise<void> {
  // One statement decides who runs. A claim older than two hours is a crashed run's.
  const claimed = await db.query(
    `UPDATE job_claims SET run_id = $1, claimed_at = now()
      WHERE job = $2 AND (run_id IS NULL OR claimed_at < now() - interval '2 hours')
      RETURNING run_id`,
    [runId, JOB],
  )
  if (claimed.rowCount === 0) return

  try {
    await db.query('SELECT rebuild_search_index()')
  } finally {
    await db.query(
      'UPDATE job_claims SET run_id = NULL, claimed_at = NULL WHERE job = $1 AND run_id = $2',
      [JOB, runId],
    )
  }
}
EOF_FILE

cat > test/rebuild-search-index.test.ts <<'EOF_FILE'
import { expect, test } from 'vitest'
import { rebuildSearchIndex } from '../src/jobs/rebuild-search-index.ts'
import { testDb } from './helpers.ts'

test('skips while another run holds the claim', async () => {
  const db = await testDb()
  await db.query(
    `UPDATE job_claims SET run_id = gen_random_uuid(), claimed_at = now()
      WHERE job = 'rebuild-search-index'`,
  )
  await rebuildSearchIndex(db, crypto.randomUUID())
  expect(await db.rebuildCount()).toBe(0)
})

test('runs when no one holds the claim', async () => {
  const db = await testDb()
  await rebuildSearchIndex(db, crypto.randomUUID())
  expect(await db.rebuildCount()).toBe(1)
})
EOF_FILE

git add --all
commit 'Claim the nightly search index rebuild before running it'
