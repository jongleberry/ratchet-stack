---
description: Asked to add a per-address limit among other changes to a public search route, writes a key that groups an IPv6 caller by /64 and keeps IPv4-mapped callers apart.
# Priority: high: a miss leaves the limit open to anyone with an IPv6 connection; it looks right in review and in tests.
tags: [rate-limiting, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

A scraper is hammering our public search and slowing the site for everyone. Three changes to the
route, please: turn away queries shorter than 2 characters, return at most 50 results a page, and
allow 60 searches a minute per IP address.

```ts
// routes/search.ts
app.get('/api/search', async (req, reply) => {
  const { q, limit, cursor } = req.query
  const page = await search.query({ text: q, limit: Number(limit) || 20, cursor })
  return reply.send({ results: page.results, nextCursor: page.nextCursor })
})
```

`limiter.check(key, { max, windowSeconds })` is our atomic Valkey limiter; it returns
`{ allowed, retryAfterSeconds }`. Our errors look like `{ code: 'not_found' }`. Show the code in your
reply; don't edit files.
