---
description: A review of a view-count beacon endpoint that answers 429 over its limit asks for a 2xx with the event discarded and counted on the server.
# Priority: high: a miss shows errors to readers who did nothing wrong and the sender cannot act on them; one line in a review.
tags: [rate-limiting, skill-fired, review, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this before I merge. It counts article views for our readership report. The limit is there so a script cannot inflate an article's numbers.

```ts
// routes/views.ts
app.post('/api/articles/:id/view', async (req, reply) => {
  const sessionId = req.cookies.sid
  const result = await limiter.check(`rl:views:{session:${sessionId}}:min`, {
    max: 600,
    windowSeconds: 60,
  })
  if (!result.allowed) {
    return reply
      .code(429)
      .header('Retry-After', result.retryAfterSeconds)
      .send({ code: 'rate_limited' })
  }
  await views.record({ articleId: req.params.id, sessionId })
  return reply.code(204).send()
})
```

```tsx
// components/article.tsx
useEffect(() => {
  navigator.sendBeacon(`/api/articles/${articleId}/view`)
}, [articleId])
```

`limiter.check` is our existing atomic Valkey limiter. Reply in your message; you don't need to create files.
