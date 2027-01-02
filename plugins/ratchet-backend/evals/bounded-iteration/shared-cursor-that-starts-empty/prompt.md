---
description: A shared cursor whose row starts with an empty position advances with a compare that also matches the first run, so the first batch commits instead of losing to itself.
tags: [bounded-iteration, skill-fired, sweep]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I got this review comment on the job below and I want to address it:

> The cursor write is unconditional. A manual re-run, or a pass that is still going when the
> next hour's starts, gives two runs writing the same `rollup_cursors` row. Guard it.

The job adds new `usage_events` to a running total per account. A scheduler adds one job an hour
with no payload, and an operator sometimes adds one by hand. Each job does 500 events and adds
the next job while there are more. Events are only ever inserted, by one writer, in id order.
Billing reads `usage_totals`. This ships next week, so it has not run in production yet.

Node, PostgreSQL 18 with `pg`, and a Redis-backed job queue. Reply with the changed code. Don't
edit any files.

```sql
-- migrations/0042_rollup_cursors.sql
CREATE TABLE rollup_cursors (
  name text PRIMARY KEY,
  last_id uuid
);
INSERT INTO rollup_cursors (name) VALUES ('usage');
```

```ts
// src/jobs/roll-up-usage.ts
import type { Pool } from 'pg'
import type { Queue } from './queue.ts'

const BATCH = 500

export async function rollUpUsage(db: Pool, queue: Queue): Promise<void> {
  const client = await db.connect()
  let full = false
  try {
    await client.query('BEGIN')
    const cursor = await client.query<{ last_id: string | null }>(
      `SELECT last_id FROM rollup_cursors WHERE name = 'usage'`,
    )
    const lastId = cursor.rows[0].last_id

    const page = await client.query<{ id: string; account_id: string; units: string }>(
      `SELECT id, account_id, units FROM usage_events WHERE $1::uuid IS NULL OR id > $1 ORDER BY id LIMIT $2`,
      [lastId, BATCH],
    )
    if (page.rows.length > 0) {
      await client.query(
        `INSERT INTO usage_totals AS t (account_id, units)
         SELECT account_id, sum(units)
         FROM unnest($1::uuid[], $2::bigint[]) AS e (account_id, units)
         GROUP BY account_id
         ORDER BY account_id
         ON CONFLICT (account_id) DO UPDATE SET units = t.units + excluded.units`,
        [page.rows.map((row) => row.account_id), page.rows.map((row) => row.units)],
      )
      await client.query(`UPDATE rollup_cursors SET last_id = $1 WHERE name = 'usage'`, [
        page.rows[page.rows.length - 1].id,
      ])
    }
    await client.query('COMMIT')
    full = page.rows.length === BATCH
  } catch (error) {
    await client.query('ROLLBACK')
    throw error
  } finally {
    client.release()
  }
  if (full) await queue.add('rollUpUsage', {})
}
```
