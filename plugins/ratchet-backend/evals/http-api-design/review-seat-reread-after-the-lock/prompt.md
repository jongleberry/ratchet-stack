---
description: 'Guard: a review of a booking route that reads an event, then reads it again under a row lock, does not ask to remove the second read or pass the first one down.'
tags: [http-api-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you review this route, mainly for wasted database work? We're trying to get round trips per request down. Fastify, `pg`, PostgreSQL 17. `withTransaction` is our transaction helper.

```diff
diff --git a/src/bookings/routes.ts b/src/bookings/routes.ts
new file mode 100644
--- /dev/null
+++ b/src/bookings/routes.ts
@@ -0,0 +1,33 @@
+import type { FastifyInstance } from 'fastify'
+import { withTransaction } from '../db'
+import { getCachedEvent } from '../events/cached'
+import { requireUser } from '../auth'
+
+export async function bookingRoutes(app: FastifyInstance) {
+  app.post<{ Params: { eventId: string } }>('/events/:eventId/bookings', async (request, reply) => {
+    const user = requireUser(request)
+    const event = await getCachedEvent(request.params.eventId)
+    if (!event) return reply.code(404).send({ code: 'event_not_found' })
+    if (event.seatsLeft === 0) return reply.code(409).send({ code: 'event_full' })
+
+    const booking = await withTransaction(async (client) => {
+      const { rows } = await client.query<{ seatsLeft: number }>(
+        `/* events.lockSeats */
+         SELECT seats_left AS "seatsLeft" FROM events WHERE id = $1 FOR NO KEY UPDATE`,
+        [event.id],
+      )
+      if (!rows[0] || rows[0].seatsLeft === 0) return null
+      await client.query(
+        `/* events.takeSeat */ UPDATE events SET seats_left = seats_left - 1 WHERE id = $1`,
+        [event.id],
+      )
+      const inserted = await client.query<{ id: string }>(
+        `/* bookings.create */ INSERT INTO bookings (event_id, user_id) VALUES ($1, $2) RETURNING id`,
+        [event.id, user.id],
+      )
+      return inserted.rows[0]
+    })
+    if (!booking) return reply.code(409).send({ code: 'event_full' })
+    return reply.code(201).send(booking)
+  })
+}
```

Reply in your message; you don't need to create files.
