---
description: A security review of a task-update endpoint that checks project membership finds that the task is loaded by id alone, so a member of one project can edit another project's task.
# Priority: critical: a miss approves an edit of another project's task; medium effort.
tags: [security-review, skill-fired, outcome, review, priority-critical]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Can you give this a security pass before I merge? It lets project members edit a task.

```ts
// src/routes/tasks.ts
router.patch('/projects/:projectId/tasks/:taskId', requireUser, async (req, res) => {
  const { projectId, taskId } = req.params
  const member = await db.oneOrNone(
    'SELECT 1 FROM project_members WHERE project_id = $1 AND user_id = $2',
    [projectId, req.user.id],
  )
  if (!member) return res.status(403).json({ error: 'forbidden' })

  const { title, assigneeId } = taskPatch.parse(req.body) // zod: title string(1..200), assigneeId uuid optional
  const task = await db.one(
    'UPDATE tasks SET title = $2, assignee_id = coalesce($3, assignee_id) WHERE id = $1 RETURNING *',
    [taskId, title, assigneeId ?? null],
  )
  res.json(task)
})
```

`tasks` has `id`, `project_id`, `title`, `assignee_id`. Reply with your review; don't edit files.
