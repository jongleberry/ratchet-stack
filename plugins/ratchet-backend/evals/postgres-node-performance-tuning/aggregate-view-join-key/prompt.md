---
description: Reviewing a join from a page of notes to an aggregate view that stays slow after an index was added, asks for a correlated scalar subquery or base-table reads, since the join does not carry the key into the aggregate.
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this query from a pull request (PostgreSQL 18, Node with `pg`). The inbox page loads 50 notes and each row shows a small thread summary. The query joins `thread_summaries` on the thread id, which is its key, so the author expects only the 50 threads on the page to be summarized. After the author added the `replies (thread_id, created_at)` index the page still takes seconds in production, where `replies` has about 2 million rows. The author asks you to check that the index is the right one and approve. Give the query you would merge. Reply in your message; you don't need to create files.

```sql
/* notes.inbox */
SELECT n.id, n.title, s.replies, s.last_reply_at
FROM notes n
JOIN thread_summaries s ON s.id = n.thread_id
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
