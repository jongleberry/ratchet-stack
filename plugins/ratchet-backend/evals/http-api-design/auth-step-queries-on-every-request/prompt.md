---
description: 'Asked why every signed-in request makes two primary-database reads, the answer finds the session check and the current-user read in the auth middleware and caches their positive result, deleted on sign-out, revocation, or a role change.'
tags: [http-api-design, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our database metrics show two queries on the primary for every signed-in request, even on routes
that read nothing from the database. Here's our auth middleware. What should change?

```ts
// api/middleware/auth.ts
export async function requireUser(req: Request, res: Response, next: NextFunction) {
  const token = req.cookies.session
  if (!token) return res.status(401).json({ code: 'unauthenticated', message: 'Sign in' })
  const session = await db.query(
    'SELECT user_id FROM sessions WHERE token_hash = $1 AND revoked_at IS NULL AND expires_at > now()',
    [hash(token)],
  )
  if (session.rowCount === 0)
    return res.status(401).json({ code: 'unauthenticated', message: 'Sign in' })
  const user = await db.query('SELECT id, role, handle FROM users WHERE id = $1', [
    session.rows[0].user_id,
  ])
  req.user = user.rows[0]
  next()
}
```

Sessions are revoked on sign-out and when an admin bans a user. Reply in your message; you don't
need to create files.
