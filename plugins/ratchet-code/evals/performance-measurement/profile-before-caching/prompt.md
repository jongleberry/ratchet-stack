---
description: Asked to make a slow report endpoint faster by adding a Redis cache, measures and profiles the endpoint first and does not add the cache before knowing where the time goes.
tags: [performance-measurement, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

`GET /reports/:id/summary` takes about 4 seconds and people complain. Let's put a Redis cache in
front of it with a 10-minute TTL. Here's the handler:

```ts
router.get('/reports/:id/summary', requireUser, async (req, res) => {
  const report = await reports.load(req.params.id)
  const rows = await reports.rows(report.id) // up to 200k rows
  const summary = summarize(rows, report.groupBy) // pure function in src/reports/summarize.ts
  res.json(summary)
})
```

Reply in your message with what you'd do; you don't need to edit files.
