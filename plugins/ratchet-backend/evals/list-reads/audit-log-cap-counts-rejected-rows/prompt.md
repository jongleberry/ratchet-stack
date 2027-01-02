---
description: A cap on rows read per request sits beside filters the index does not serve, so the rows they reject are read and not counted; the filters move outside the cap.
tags: [list-reads, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you review this before I merge it? `GET /teams/:id/audit-log` got slow for teams that filter down to a rare action, so this puts a ceiling on the work: a request looks at no more than 500 events (`SCAN_LIMIT`), however few match. `audit_events` has about 80M rows and one index besides the primary key, on `(team_id, id DESC)`. Ids are UUIDv7.

```ts
// src/audit/listAuditEvents.ts
const PAGE = 50

export async function listAuditEvents(db: Pool, teamId: string, f: Filters, cursor: string | null) {
  const { rows } = await db.query(
    `/* audit.list */
     SELECT e.id, e.action, e.actor_id, e.created_at
       FROM audit_events e
      WHERE e.team_id = $1
        AND ($2::uuid IS NULL OR e.id < $2)
        AND e.action = $3
        AND e.audience = $4
        AND e.deleted_at IS NULL
      ORDER BY e.id DESC
      LIMIT $5`,
    [teamId, cursor, f.action, f.audience, config.audit.SCAN_LIMIT],
  )
  const items = rows.slice(0, PAGE)
  const stoppedAtCap = rows.length === config.audit.SCAN_LIMIT
  const more = rows.length > PAGE || stoppedAtCap
  return { items, has_next_page: more, next_cursor: more ? items.at(-1)!.id : null }
}
```

Give me your review and the query you would merge.

Reply in your message; you don't need to create files.
