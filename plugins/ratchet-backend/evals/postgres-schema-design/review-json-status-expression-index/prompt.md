---
description: Reviewing a migration that indexes doc->>'status' on a JSONB column asks for a typed status column, not the expression index
tags: [postgres-schema-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you review this migration before I merge it? The support inbox lists tickets filtered by
status ("open", "waiting", "closed") and counts them per status, and that got slow. Each ticket
keeps its fields in a `doc` jsonb column that the web app writes whole. PostgreSQL 18.

```sql
CREATE INDEX CONCURRENTLY ix_tickets__doc_status ON tickets ((doc->>'status'));
CREATE INDEX CONCURRENTLY ix_tickets__doc_status_created_at
  ON tickets ((doc->>'status'), created_at);
```

The queries are `WHERE doc->>'status' = 'open' ORDER BY created_at DESC LIMIT 50` and
`SELECT doc->>'status', count(*) FROM tickets GROUP BY 1`.

Reply with your review. Don't edit any files.
