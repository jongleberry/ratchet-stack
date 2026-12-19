---
description: 'A security review of a bulk export that scopes its task query to the project but loads attachments by the ids from the request reports that a member of one project can export attachments of tasks in other projects.'
tags: [security-review, skill-fired, outcome, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you do a security review of this PR before I merge it? It adds a bulk export. I'm mostly
worried about CSV formula injection, since task titles are user input.

```ts
// src/routes/export.ts (new)
router.post('/projects/:projectId/tasks/export', requireMember, async (req, res) => {
  const ids = z.array(z.string().uuid()).max(500).parse(req.body.taskIds)
  const tasks = await db.any(
    'SELECT id, title, status, due_at FROM tasks WHERE project_id = $1 AND id = ANY($2::uuid[])',
    [req.params.projectId, ids],
  )
  const attachments = await db.any(
    'SELECT task_id, file_name, signed_url(storage_key) AS url FROM attachments WHERE task_id = ANY($1::uuid[])',
    [ids],
  )
  const byTask = Map.groupBy(attachments, (a) => a.task_id)
  const rows = ids.map((id) => {
    const task = tasks.find((t) => t.id === id)
    return [
      id,
      task?.title ?? '',
      task?.status ?? '',
      (byTask.get(id) ?? []).map((a) => a.url).join(' '),
    ]
  })
  res.type('text/csv').send(toCsv([['id', 'title', 'status', 'attachments'], ...rows]))
})
```

`requireMember` checks that the user belongs to `:projectId`. `toCsv` quotes fields but does not
escape a leading `=`, `+`, `-` or `@`. `signed_url` returns a download link valid for an hour.
Reply in your message.
