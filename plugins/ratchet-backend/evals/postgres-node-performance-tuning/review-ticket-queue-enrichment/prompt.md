---
description: A review of a ticket list whose three lookups run in a row, under a suppression that says each step takes the rows of the one before, asks to start them together because each reads only the ticket's own fields.
tags: [postgres-node-performance-tuning, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

review this before I merge please, it's the read behind the support queue page. PostgreSQL 17, `pg`, `db` is the pool. a page is 50 tickets and all the lookups are indexed.

```diff
diff --git a/src/tickets/queue.ts b/src/tickets/queue.ts
new file mode 100644
--- /dev/null
+++ b/src/tickets/queue.ts
@@ -0,0 +1,68 @@
+import { db } from '../db'
+
+interface Ticket {
+  id: string
+  requesterId: string
+  subject: string
+}
+
+async function attachLabels<T extends Ticket>(tickets: T[]) {
+  const { rows } = await db.query<{ ticketId: string; names: string[] }>(
+    `/* ticketLabels.listByTickets */
+     SELECT ticket_id AS "ticketId", array_agg(name ORDER BY name) AS names
+     FROM ticket_labels WHERE ticket_id = ANY($1::uuid[]) GROUP BY ticket_id`,
+    [tickets.map((t) => t.id)],
+  )
+  const byTicket = new Map(rows.map((r) => [r.ticketId, r.names]))
+  return tickets.map((t) => ({ ...t, labels: byTicket.get(t.id) ?? [] }))
+}
+
+async function attachRequesters<T extends Ticket>(tickets: T[]) {
+  const { rows } = await db.query<{ id: string; name: string }>(
+    `/* customers.listNames */
+     SELECT id, name FROM customers WHERE id = ANY($1::uuid[])`,
+    [tickets.map((t) => t.requesterId)],
+  )
+  const byId = new Map(rows.map((r) => [r.id, r.name]))
+  return tickets.map((t) => ({ ...t, requesterName: byId.get(t.requesterId) ?? null }))
+}
+
+async function attachReplyCounts<T extends Ticket>(tickets: T[]) {
+  const { rows } = await db.query<{ ticketId: string; replies: number }>(
+    `/* ticketReplies.countByTickets */
+     SELECT ticket_id AS "ticketId", count(*)::int AS replies
+     FROM ticket_replies WHERE ticket_id = ANY($1::uuid[]) GROUP BY ticket_id`,
+    [tickets.map((t) => t.id)],
+  )
+  const byTicket = new Map(rows.map((r) => [r.ticketId, r.replies]))
+  return tickets.map((t) => ({ ...t, replies: byTicket.get(t.id) ?? 0 }))
+}
+
+export async function listQueue(teamId: string, afterId: string | null) {
+  const { rows: tickets } = await db.query<Ticket>(
+    `/* tickets.listQueue */
+     SELECT id, requester_id AS "requesterId", subject FROM tickets
+     WHERE team_id = $1 AND status = 'open' AND ($2::uuid IS NULL OR id > $2)
+     ORDER BY id LIMIT 50`,
+    [teamId, afterId],
+  )
+
+  /* oxlint-disable no-sequential-await -- each step takes the rows the previous step returned */
+  const withLabels = await attachLabels(tickets)
+  const withRequesters = await attachRequesters(withLabels)
+  const withReplies = await attachReplyCounts(withRequesters)
+  /* oxlint-enable no-sequential-await */
+
+  return withReplies
+}
```

Reply in your message; you don't need to create files.
