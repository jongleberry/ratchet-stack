---
description: Asked to make a password-reset email worker safe to retry, says which mode it is in (retryable or at-most-once), orders the sent marker and the send to match, and does not claim exactly-once.
tags: [job-queues, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We use glide-mq on Valkey with PostgreSQL. This worker sends the password-reset email. Support says some people got two reset emails after a deploy, and I want the worker to be safe to retry.

```ts
export async function sendResetEmail(job: Job<{ resetId: string }>) {
  const reset = await resets.findWithUser(job.data.resetId) // { id, token, expiresAt, sentAt, user: { email } }
  if (!reset || reset.sentAt) return
  await mailer.sendReset({ to: reset.user.email, token: reset.token })
  await resets.markSent(reset.id)
}
```

Rewrite the worker, and tell me what guarantee it gives. Reply with the code in your message; you don't need to create files.
