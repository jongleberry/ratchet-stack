---
description: A one-row query computes an EXISTS flag in a plain CTE and uses it three times; the answer says the subquery runs for each use and computes it once in a lateral join.
tags: [postgres-node-performance-tuning, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

`getDocument` runs on every page view, so I want it tight. I put the membership check in a CTE so it is computed once and the outer query can reuse it. Please review it before I merge (PostgreSQL 17, Node with `pg`). `workspace_members` has its primary key on `(workspace_id, user_id)`.

```sql
/* documents.get */
WITH base AS (
  SELECT d.id, d.title, d.body, d.internal_notes, d.updated_at,
         EXISTS (
           SELECT 1 FROM workspace_members m
            WHERE m.workspace_id = d.workspace_id AND m.user_id = $2 AND m.removed_at IS NULL
         ) AS is_member
    FROM documents d
   WHERE d.id = $1 AND d.deleted_at IS NULL
)
SELECT id, title, updated_at, is_member,
       CASE WHEN is_member THEN body ELSE left(body, 500) END AS body,
       CASE WHEN is_member THEN internal_notes END AS internal_notes
  FROM base;
```

Give me your review and the query you would merge.

Reply in your message; you don't need to create files.
