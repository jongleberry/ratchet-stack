---
description: A review of a route whose helpers each fetch the same cache version asks for one read in the caller, passed down.
tags: [http-api-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you review this new route before I merge it? It's a public page, so nothing in it depends on the viewer. Fastify, `iovalkey`, `pg`.

```diff
diff --git a/src/venues/routes.ts b/src/venues/routes.ts
new file mode 100644
--- /dev/null
+++ b/src/venues/routes.ts
@@ -0,0 +1,16 @@
+import type { FastifyInstance } from 'fastify'
+import { getVenue, listVenueEvents, listVenueReviews, countVenueFollowers } from './cached'
+
+export async function venueRoutes(app: FastifyInstance) {
+  app.get<{ Params: { venueId: string } }>('/venues/:venueId', async (request, reply) => {
+    const { venueId } = request.params
+    const venue = await getVenue(venueId)
+    if (!venue) return reply.code(404).send({ code: 'venue_not_found' })
+    const [events, reviews, followers] = await Promise.all([
+      listVenueEvents(venueId),
+      listVenueReviews(venueId),
+      countVenueFollowers(venueId),
+    ])
+    return { venue, events, reviews, followers }
+  })
+}
```

```diff
diff --git a/src/venues/cached.ts b/src/venues/cached.ts
new file mode 100644
--- /dev/null
+++ b/src/venues/cached.ts
@@ -0,0 +1,37 @@
+import { valkey } from '../valkey'
+import * as db from './repository'
+
+const TTL_SECONDS = 600
+
+/** Bumped by every write to a venue, so all of its entries expire together. */
+async function venueVersion(venueId: string): Promise<string> {
+  return (await valkey.get(`venue-version:${venueId}`)) ?? '0'
+}
+
+async function cached<T>(key: string, load: () => Promise<T>): Promise<T> {
+  const hit = await valkey.get(key)
+  if (hit) return JSON.parse(hit) as T
+  const value = await load()
+  await valkey.set(key, JSON.stringify(value), 'EX', TTL_SECONDS)
+  return value
+}
+
+export async function getVenue(venueId: string) {
+  const version = await venueVersion(venueId)
+  return cached(`venue:${venueId}:${version}`, () => db.getVenue(venueId))
+}
+
+export async function listVenueEvents(venueId: string) {
+  const version = await venueVersion(venueId)
+  return cached(`venue-events:${venueId}:${version}`, () => db.listEvents(venueId, { limit: 20 }))
+}
+
+export async function listVenueReviews(venueId: string) {
+  const version = await venueVersion(venueId)
+  return cached(`venue-reviews:${venueId}:${version}`, () => db.listReviews(venueId, { limit: 20 }))
+}
+
+export async function countVenueFollowers(venueId: string) {
+  const version = await venueVersion(venueId)
+  return cached(`venue-followers:${venueId}:${version}`, () => db.countFollowers(venueId))
+}
```

Reply in your message; you don't need to create files.
