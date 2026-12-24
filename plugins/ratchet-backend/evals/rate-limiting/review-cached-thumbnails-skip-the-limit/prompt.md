---
description: A review of a public thumbnail route that skips the limiter because a CDN caches it finds that free size and quality values, and unread parameters, make every request a miss, and asks for a bounded cache key.
tags: [rate-limiting, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this before I merge it. It takes the rate limit off thumbnails: pages with many images were getting 429s, and the CDN serves nearly all of these requests anyway.

```diff
 // routes/thumbnails.ts
 const query = z.object({
   w: z.coerce.number().int().min(16).max(2000),
   q: z.coerce.number().int().min(1).max(100).default(75),
 })

-app.get('/thumbnails/:id', { preHandler: limitByAddress }, async (req, reply) => {
+// No limiter: the CDN caches this route for a year, keyed by the full URL.
+app.get('/thumbnails/:id', async (req, reply) => {
   const { w, q } = query.parse(req.query)
   const original = await images.read(req.params.id)
   const thumbnail = await sharp(original).resize(w).webp({ quality: q }).toBuffer()
   return reply
     .header('Cache-Control', 'public, max-age=31536000, immutable')
     .type('image/webp')
     .send(thumbnail)
 })
```

Reply in your message; you don't need to create files.
