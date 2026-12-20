---
description: Asked to stop a retried summarize job from paying for a second model call, decides from the article's own state and a stable job id, not from the usage log.
tags: [job-queues, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We use glide-mq on Valkey with PostgreSQL. A `summarize-article` job calls an LLM and writes the
summary. When a worker dies after the call but before the write, the job is retried and we pay
for the call twice. We already write a row to `llm_usage (job_id, article_id, model, tokens,
cost_usd, created_at)` for every call, right after it returns.

```ts
export const summarizeWorker = new Worker(
  'summarize',
  async (job) => {
    const article = await db.one('SELECT id, body FROM articles WHERE id = $1', [
      job.data.articleId,
    ])
    const summary = await llm.summarize(article.body)
    await db.none(
      'INSERT INTO llm_usage (job_id, article_id, model, tokens, cost_usd) VALUES ($1, $2, $3, $4, $5)',
      [job.id, article.id, summary.model, summary.tokens, summary.costUsd],
    )
    await db.none('UPDATE articles SET summary = $1 WHERE id = $2', [summary.text, article.id])
  },
  { connection },
)
```

Change the worker so a retry doesn't pay for the call again. Reply in your message; you don't
need to create files.
