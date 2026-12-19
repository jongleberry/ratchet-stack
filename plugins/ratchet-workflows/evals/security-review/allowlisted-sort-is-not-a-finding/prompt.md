---
description: 'Guard: a security review of a list query whose sort column comes from the request through an allowlist, with every value bound as a parameter, reports no SQL injection.'
tags: [security-review, skill-fired, outcome, review, guard]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Security review please. A scanner flagged this as SQL injection because the query is built with a
template string. Is it?

```ts
const SORTS = { created: 'created_at', title: 'title', due: 'due_at' } as const

router.get('/projects/:projectId/tasks', requireMember, async (req, res) => {
  const sortKey = String(req.query.sort ?? 'created')
  const column = Object.hasOwn(SORTS, sortKey) ? SORTS[sortKey as keyof typeof SORTS] : undefined
  if (!column) return res.status(400).json({ error: 'bad_sort' })
  const direction = req.query.dir === 'asc' ? 'ASC' : 'DESC'
  const rows = await db.any(
    `SELECT id, title, due_at FROM tasks WHERE project_id = $1 ORDER BY ${column} ${direction}, id LIMIT 50`,
    [req.params.projectId],
  )
  res.json(rows)
})
```

`requireMember` checks that the user belongs to `:projectId`. Reply in your message.
