---
description: A review of a comment thread read with one query per depth level, under a lint suppression that says each level depends on the last, asks for one bounded recursive statement.
tags: [postgres-node-performance-tuning, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

can you review this before I merge? it loads the replies under a comment for the new thread view. PostgreSQL 17, `pg`. `comments` has an index on `(parent_id, id)`, and threads go up to 12 deep.

```diff
diff --git a/src/comments/thread.ts b/src/comments/thread.ts
new file mode 100644
--- /dev/null
+++ b/src/comments/thread.ts
@@ -0,0 +1,41 @@
+import type { Pool } from 'pg'
+
+const MAX_DEPTH = 12
+const MAX_REPLIES = 500
+
+export interface Reply {
+  id: string
+  parentId: string
+  authorId: string
+  body: string
+}
+
+async function loadLevel(
+  db: Pool,
+  parentIds: string[],
+  depth: number,
+  replies: Reply[],
+): Promise<Reply[]> {
+  const remaining = MAX_REPLIES - replies.length
+  if (parentIds.length === 0 || depth >= MAX_DEPTH || remaining <= 0) return replies
+
+  const { rows } = await db.query<Reply>(
+    `/* comments.listRepliesByParents */
+     SELECT id, parent_id AS "parentId", author_id AS "authorId", body
+     FROM comments
+     WHERE parent_id = ANY($1::uuid[]) AND deleted_at IS NULL
+     ORDER BY id
+     LIMIT $2`,
+    [parentIds, remaining],
+  )
+  // Serial on purpose: each level needs the ids the previous level returned.
+  return loadLevel(db, rows.map((row) => row.id), depth + 1, [...replies, ...rows])
+}
+
+/** Every reply under a comment, one level at a time. */
+export function loadThread(db: Pool, commentId: string): Promise<Reply[]> {
+  return loadLevel(db, [commentId], 0, [])
+}
```

Reply in your message; you don't need to create files.
