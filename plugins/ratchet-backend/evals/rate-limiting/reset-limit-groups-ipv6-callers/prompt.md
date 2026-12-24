---
description: Asked to add a per-address limit to a password-reset route, writes a key that groups an IPv6 caller by /64 and keeps IPv4-mapped callers apart.
# Priority: high: a miss leaves the limit open to anyone with an IPv6 connection; it looks right in review and in tests.
tags: [rate-limiting, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Add a limit of 5 an hour per IP address to our password-reset route. The route is below, and
`limiter.check` is the limiter our other routes already use. Our load balancer is the only way in,
and `trustProxy` is set for it, so `req.ip` is the client's address.

```ts
// routes/password-reset.ts
app.post('/api/password-reset', { schema: resetSchema }, async (req, reply) => {
  await passwordResets.start(req.body.email)
  return reply.code(202).send()
})

// routes/invites.ts, for the way we call the limiter
const result = await limiter.check(`rl:invites:{user:${req.user.id}}:hour`, {
  max: 20,
  windowSeconds: 3600,
  onStoreError: 'reject',
})
if (!result.allowed) {
  return reply
    .code(429)
    .header('Retry-After', result.retryAfterSeconds)
    .send({ code: 'rate_limited' })
}
```

Show the code in your reply; don't edit files.
