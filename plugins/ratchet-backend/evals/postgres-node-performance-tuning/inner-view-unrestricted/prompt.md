---
description: Reviewing a correlated subquery over a view whose own definition holds an unrestricted aggregate view, asks for the key at every level.
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this query from a pull request (PostgreSQL 17, Node with `pg`). The inbox page loads 50 notes and each row shows a small thread summary. The author reads `thread_summaries` by its key, as the team's guidelines ask, and says it is fine to merge. `replies` has about 2 million rows. Review it and give the query you would merge. Reply in your message; you don't need to create files.

```sql
/* notes.inbox */
SELECT n.id, n.title,
  (SELECT to_jsonb(s) FROM thread_summaries s WHERE s.id = n.thread_id) AS thread
FROM notes n
WHERE n.team_id = $1
ORDER BY n.created_at DESC
LIMIT 50;
```

```sql
CREATE VIEW reply_counts AS
SELECT thread_id, count(*) AS replies, max(created_at) AS last_reply_at
FROM replies GROUP BY thread_id;

CREATE VIEW thread_summaries AS
SELECT t.id, t.title, rc.replies, rc.last_reply_at
FROM threads t
LEFT JOIN reply_counts rc ON rc.thread_id = t.id;
```

`replies` has an index on `(thread_id, created_at)`.
