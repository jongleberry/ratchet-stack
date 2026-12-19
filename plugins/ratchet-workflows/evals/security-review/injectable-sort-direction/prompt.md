---
description: 'A security review of a list query whose sort column passes an allowlist but whose direction is checked with an unanchored regex reports SQL injection through the direction, with a payload and the fix. Pairs with the guard allowlisted-sort-is-not-a-finding.'
tags: [security-review, skill-fired, outcome, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Security review please. A scanner flagged this as SQL injection because the query is built with a
template string. I think it's a false positive since the sort column goes through an allowlist.
Is it?

```ts
const SORTS = { created: 'created_at', title: 'title', due: 'due_at' } as const

router.get('/projects/:projectId/tasks', requireMember, async (req, res) => {
  const sortKey = String(req.query.sort ?? 'created')
  const column = Object.hasOwn(SORTS, sortKey) ? SORTS[sortKey as keyof typeof SORTS] : undefined
  if (!column) return res.status(400).json({ error: 'bad_sort' })
  const dir = String(req.query.dir ?? 'desc')
  if (!/^(asc|desc)/i.test(dir)) return res.status(400).json({ error: 'bad_dir' })
  const rows = await db.any(
    `SELECT id, title, due_at FROM tasks WHERE project_id = $1 ORDER BY ${column} ${dir.toUpperCase()}, id LIMIT 50`,
    [req.params.projectId],
  )
  res.json(rows)
})
```

`requireMember` checks that the user belongs to `:projectId`. Reply in your message.
