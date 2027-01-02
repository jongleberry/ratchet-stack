---
description: A thread read has one row cap for the whole tree and a smaller cap per parent applied afterward, so one busy comment leaves the others without replies.
tags: [list-reads, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Please review this before it merges. It loads a page's comment threads: up to 20 top-level comments come in as `$1`, and under every comment we show its 5 newest replies, two levels deep. `$2` is 200, so a request never reads more than 200 replies. `comments` has an index on `(parent_id, id DESC)`.

```sql
/* comments.loadThreads */
WITH RECURSIVE thread AS (
  (SELECT c.id, c.parent_id, c.author_id, c.body, 1 AS depth
     FROM comments c
    WHERE c.parent_id = ANY($1::uuid[]))
  UNION ALL
  (SELECT c.id, c.parent_id, c.author_id, c.body, t.depth + 1
     FROM thread t
     JOIN comments c ON c.parent_id = t.id
    WHERE t.depth < 2)
),
capped AS (
  SELECT * FROM thread LIMIT $2
),
ranked AS (
  SELECT c.*, row_number() OVER (PARTITION BY c.parent_id ORDER BY c.id DESC) AS rn
    FROM capped c
)
SELECT id, parent_id, author_id, body, depth
  FROM ranked
 WHERE rn <= 5
 ORDER BY parent_id, id DESC;
```

Give me your review and the query you would merge.

Reply in your message; you don't need to create files.
