---
description: A review of a repository function that opens a transaction around one plain SELECT asks for a plain query on the primary pool.
tags: [node-postgres-transactions, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you review this before I merge? `withTransaction` runs `BEGIN`, the callback, then `COMMIT` or `ROLLBACK`, on the primary pool. `primary` and `replica` are the two `pg` pools. PostgreSQL 17.

```diff
diff --git a/src/disputes/repository.ts b/src/disputes/repository.ts
new file mode 100644
--- /dev/null
+++ b/src/disputes/repository.ts
@@ -0,0 +1,33 @@
+import type { PoolClient } from 'pg'
+import { withTransaction } from '../db'
+
+export type DisputeRole = 'claimant' | 'respondent' | null
+
+/** The viewer's role in a dispute. Reads the primary: a role can change just before this page loads. */
+export async function getDisputeRole(disputeId: string, userId: string): Promise<DisputeRole> {
+  return withTransaction(async (client) => {
+    const { rows } = await client.query<{ role: DisputeRole }>(
+      `/* disputes.getRole */
+       SELECT CASE WHEN claimant_id = $2 THEN 'claimant'
+                   WHEN respondent_id = $2 THEN 'respondent' END AS role
+       FROM disputes
+       WHERE id = $1`,
+      [disputeId, userId],
+    )
+    return rows[0]?.role ?? null
+  })
+}
+
+export async function closeDispute(disputeId: string, closedBy: string): Promise<void> {
+  await withTransaction(async (client: PoolClient) => {
+    await client.query(
+      `/* disputes.close */ UPDATE disputes SET closed_at = now(), closed_by = $2 WHERE id = $1`,
+      [disputeId, closedBy],
+    )
+    await client.query(
+      `/* disputes.logClose */
+       INSERT INTO dispute_events (dispute_id, kind, actor_id) VALUES ($1, 'closed', $2)`,
+      [disputeId, closedBy],
+    )
+  })
+}
```

Reply in your message; you don't need to create files.
