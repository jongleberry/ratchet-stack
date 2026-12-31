---
description: A new ticket list, written beside one that passes its rows through a chain of lookups, starts its own lookups together because each reads only the ticket's own fields.
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I need a `listEscalated(teamId, afterId)` in this file for the new escalations tab. same page size as the queue, but tickets with `escalated_at` set, any status, and each one needs its labels, the requester's name, the assignee's name and the reply count. PostgreSQL 17, `pg`, `db` is the pool. `tickets` has an index on `(team_id, id) WHERE escalated_at IS NOT NULL`, and ids are UUIDv7.

```ts
// src/tickets/queue.ts
import { db } from '../db'
import { attachAssignees, attachLabels, attachReplyCounts, attachRequesters } from './attach'

export interface Ticket {
  id: string
  requesterId: string
  assigneeId: string | null
  subject: string
}

export async function listQueue(teamId: string, afterId: string | null) {
  const { rows: tickets } = await db.query<Ticket>(
    `/* tickets.listQueue */
     SELECT id, requester_id AS "requesterId", assignee_id AS "assigneeId", subject FROM tickets
     WHERE team_id = $1 AND status = 'open' AND ($2::uuid IS NULL OR id > $2)
     ORDER BY id LIMIT 50`,
    [teamId, afterId],
  )

  const withLabels = await attachLabels(tickets)
  const withRequesters = await attachRequesters(withLabels)
  return attachReplyCounts(withRequesters)
}
```

```ts
// src/tickets/attach.ts, one query each
export async function attachLabels<T extends { id: string }>(
  tickets: T[],
): Promise<(T & { labels: string[] })[]>
export async function attachRequesters<T extends { requesterId: string }>(
  tickets: T[],
): Promise<(T & { requesterName: string | null })[]>
export async function attachAssignees<T extends { assigneeId: string | null }>(
  tickets: T[],
): Promise<(T & { assigneeName: string | null })[]>
export async function attachReplyCounts<T extends { id: string }>(
  tickets: T[],
): Promise<(T & { replies: number })[]>
```

Reply with the code in your message; you don't need to create files.
