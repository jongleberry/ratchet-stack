---
description: Asked to cache a lookup that reads a replica and is evicted on write, moves the fill to the primary, so a lagging replica cannot put the old row back.
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

`getPlanLimits` runs on every API request and is our busiest query. Please cache it in Valkey, and clear the entry when the limits change. PostgreSQL 17, `pg`, `iovalkey`.

```ts
// src/billing/plan-limits.ts
import { primary, replica } from '../db'

export interface PlanLimits {
  seats: number
  projects: number
  storageGb: number
}

export async function getPlanLimits(accountId: string): Promise<PlanLimits | null> {
  const { rows } = await replica.query<PlanLimits>(
    `/* billing.getPlanLimits */
     SELECT seats, projects, storage_gb AS "storageGb"
     FROM plan_limits
     WHERE account_id = $1`,
    [accountId],
  )
  return rows[0] ?? null
}

export async function setPlanLimits(accountId: string, limits: PlanLimits): Promise<void> {
  await primary.query(
    `/* billing.setPlanLimits */
     UPDATE plan_limits SET seats = $2, projects = $3, storage_gb = $4
     WHERE account_id = $1`,
    [accountId, limits.seats, limits.projects, limits.storageGb],
  )
}
```

`src/valkey.ts` exports a connected client as `valkey`.

Give me the changed code in your message; you don't need to create files.
