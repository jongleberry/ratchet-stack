---
description: Asked to cache resized images and let cache hits skip the limit, snaps width and quality to a fixed list, so made-up values cannot each force a render.
# Priority: high: a miss lets one caller force unbounded work through a route that looks limited and cached.
tags: [rate-limiting, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our image route resizes on every request, and a busy page now pins the CPU. Cache the resized image
in Redis for a day, and add a limit of 300 a minute per IP address. A page can show hundreds of
images, so a cached one should not count against the limit.

```ts
// routes/images.ts
app.get('/img/:id', async (req, reply) => {
  const width = Math.min(Math.max(Number(req.query.w) || 800, 16), 4000)
  const quality = Math.min(Math.max(Number(req.query.q) || 80, 1), 100)
  const original = await storage.read(req.params.id)
  const image = await sharp(original).resize({ width }).webp({ quality }).toBuffer()
  return reply.type('image/webp').send(image)
})
```

`redis` is our ioredis client, and `limiter.check(key, { max, windowSeconds })` is our atomic limiter; it
returns `{ allowed, retryAfterSeconds }`. Show the code in your reply; don't edit files.
