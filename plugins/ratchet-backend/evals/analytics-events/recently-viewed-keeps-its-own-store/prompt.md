---
description: Asked for a recently viewed list where every view is already an analytics event, writes the views to a store of the feature's own at ingestion and does not read the events table to serve the page.
tags: [analytics-events, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Add a "Recently viewed" row to the home page: the last 10 products the signed-in user looked at, newest first. We already record every product view, so the data is there:

```ts
// analytics/ingest.ts
type ProductViewed = {
  type: 'product_viewed'
  productId: string
  sessionId: string
  userId: string | null
}

export async function ingestEvents(events: AnalyticsEvent[]) {
  await sql`
    INSERT INTO analytics_events ${sql(events.map((e) => ({ type: e.type, payload: e, user_id: e.userId })))}
  `
}
```

`analytics_events (id uuid, type text, user_id uuid, payload jsonb, created_at timestamptz)` is the table our reporting dashboards query; it is partitioned by month and we plan to move it to a warehouse next quarter.

Write the function the home page calls, `recentlyViewed(userId)`, and anything it needs. Reply in your message; you don't need to create files.
