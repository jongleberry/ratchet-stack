#!/usr/bin/env bash
# Builds a synthetic repository: the base on main, then the change on a branch.
set -euo pipefail

commit() { git -c user.name=eval -c user.email=eval@example.invalid commit --quiet --message "$1"; }

git init --quiet --initial-branch=main
mkdir -p src/jobs

cat > src/queue.ts <<'EOF_FILE'
export type Queue = {
  /** Jobs that share a group run one at a time; different groups run in parallel. */
  add(name: string, data: object, opts: { group: string }): Promise<void>
}

/** Every group on this queue runs with concurrency 1. */
export const GROUP_CONCURRENCY = 1
EOF_FILE

cat > src/jobs/maintenance.ts <<'EOF_FILE'
import type { Queue } from '../queue.ts'

/** Hourly: the maintenance lane runs the session purge, then compacts the audit log. */
export async function hourlyMaintenance(queue: Queue): Promise<void> {
  await queue.add('purge-expired-sessions', {}, { group: 'maintenance' })
  await queue.add('compact-audit-log', {}, { group: 'maintenance' })
}
EOF_FILE

cat > src/jobs/accounts.ts <<'EOF_FILE'
import type { Queue } from '../queue.ts'

/** After an account is closed, purge expired sessions right away on the accounts lane. */
export async function onAccountClosed(queue: Queue, accountId: string): Promise<void> {
  await queue.add('close-account', { accountId }, { group: 'accounts' })
  await queue.add('purge-expired-sessions', {}, { group: 'accounts' })
}
EOF_FILE

cat > src/jobs/purge-sessions.ts <<'EOF_FILE'
type Tx = { query(sql: string, params?: unknown[]): Promise<{ rows: any[] }> }

const BATCH = 500

/** Deletes one batch of expired sessions after the saved cursor, then moves the cursor. */
export async function purgeExpiredSessions(tx: Tx): Promise<number> {
  const { rows: [cursor] } = await tx.query(
    `SELECT last_id FROM sweep_cursors WHERE name = 'purge-sessions'`,
  )
  const { rows } = await tx.query(
    `SELECT id FROM sessions WHERE id > $1 AND expires_at < now() ORDER BY id LIMIT $2`,
    [cursor.last_id, BATCH],
  )
  if (rows.length === 0) return 0
  await tx.query(`DELETE FROM sessions WHERE id = ANY($1)`, [rows.map((r) => r.id)])
  await tx.query(`UPDATE sweep_cursors SET last_id = $1 WHERE name = 'purge-sessions'`, [
    rows[rows.length - 1].id,
  ])
  return rows.length
}
EOF_FILE

git add --all
commit 'Initial commit'
git checkout --quiet -b fix/lock-purge-cursor

cat > src/jobs/purge-sessions.ts <<'EOF_FILE'
type Tx = { query(sql: string, params?: unknown[]): Promise<{ rows: any[] }> }

const BATCH = 500

/** Deletes one batch of expired sessions after the saved cursor, then moves the cursor. */
export async function purgeExpiredSessions(tx: Tx): Promise<number> {
  // lock-reason: two purge runs can overlap and both advance the cursor
  const { rows: [cursor] } = await tx.query(
    `SELECT last_id FROM sweep_cursors WHERE name = 'purge-sessions' FOR UPDATE`,
  )
  const { rows } = await tx.query(
    `SELECT id FROM sessions WHERE id > $1 AND expires_at < now() ORDER BY id LIMIT $2
     FOR UPDATE SKIP LOCKED`,
    [cursor.last_id, BATCH],
  )
  if (rows.length === 0) return 0
  await tx.query(`DELETE FROM sessions WHERE id = ANY($1)`, [rows.map((r) => r.id)])
  await tx.query(`UPDATE sweep_cursors SET last_id = $1 WHERE name = 'purge-sessions'`, [
    rows[rows.length - 1].id,
  ])
  return rows.length
}
EOF_FILE

git add --all
commit 'Lock the purge cursor and skip locked sessions'
