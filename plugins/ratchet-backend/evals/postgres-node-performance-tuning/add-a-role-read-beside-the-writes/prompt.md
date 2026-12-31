---
description: Adding one read that must see the latest write to a repository whose only way to the primary is a transaction helper, runs it as a plain query on the primary pool.
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please add `getDisputeRole(disputeId, userId)` to this repository. It returns `'claimant'`, `'respondent'` or `null`, from the `claimant_id` and `respondent_id` columns. A role can change just before the page that calls it loads, so it must not be stale. PostgreSQL 17, `pg`.

```ts
// src/db.ts
import { Pool, type PoolClient } from 'pg'

const primary = new Pool({ connectionString: process.env.DATABASE_URL })
export const replica = new Pool({ connectionString: process.env.DATABASE_REPLICA_URL })

/** Runs `fn` in a transaction on the primary. */
export async function withTransaction<T>(fn: (client: PoolClient) => Promise<T>): Promise<T> {
  const client = await primary.connect()
  try {
    await client.query('BEGIN')
    const result = await fn(client)
    await client.query('COMMIT')
    return result
  } catch (error) {
    await client.query('ROLLBACK')
    throw error
  } finally {
    client.release()
  }
}
```

```ts
// src/disputes/repository.ts
import { replica, withTransaction } from '../db'

export async function listDisputes(accountId: string) {
  const { rows } = await replica.query(
    `/* disputes.list */
     SELECT id, title, closed_at FROM disputes WHERE account_id = $1 ORDER BY id DESC LIMIT 50`,
    [accountId],
  )
  return rows
}

export async function reassignRespondent(disputeId: string, userId: string, actorId: string) {
  await withTransaction(async (client) => {
    await client.query(
      `/* disputes.setRespondent */ UPDATE disputes SET respondent_id = $2 WHERE id = $1`,
      [disputeId, userId],
    )
    await client.query(
      `/* disputes.logReassign */
       INSERT INTO dispute_events (dispute_id, kind, actor_id) VALUES ($1, 'reassigned', $2)`,
      [disputeId, actorId],
    )
  })
}
```

Give me the changed code in your message; you don't need to create files.
