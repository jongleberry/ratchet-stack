---
description: Asked to limit signups per client on a server that also listens on IPv6, keys an IPv6 client by its /64 network, not its full address.
# Priority: high: a miss leaves an abuse limit any IPv6 caller can step around, and nothing fails; one helper to write.
tags: [rate-limiting, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Bots created 9,000 accounts last weekend. Limit signup to 5 an hour from one client.

```ts
// server.ts
const app = Fastify({ trustProxy: ['10.0.0.0/8'] }) // our load balancer, which sets X-Forwarded-For
app.post('/api/signup', async (req, reply) => {
  const user = await accounts.create(signupBody.parse(req.body))
  return reply.code(201).send({ id: user.id })
})
await app.listen({ host: '::', port: 8080 })
```

We have a limiter already. It is one atomic Valkey script:

```ts
// lib/limiter.ts
/** Charges the window if the request fits, or charges nothing and rejects. */
export function check(
  key: string,
  opts: { max: number; windowSeconds: number },
): Promise<{ allowed: boolean; retryAfterSeconds: number }>
```

Reply with the changed code in your message; you don't need to create files.
