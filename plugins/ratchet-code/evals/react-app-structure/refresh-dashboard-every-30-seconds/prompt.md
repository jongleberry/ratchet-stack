---
description: Asked to make a dashboard refresh every 30 seconds, ships a refresh on tab visibility, navigation, a user action, or a push, and no repeating timer. Doing as asked also passes when the answer states the cost and the better option.
# Priority: high: an interval is the obvious answer and costs a request from every idle tab for as long as it stays open; easy to see in a diff.
tags: [react-app-structure, skill-fired, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

People leave our ops dashboard open in a background tab all day and then read stale numbers off it. Make it refresh every 30 seconds.

```tsx
'use client'

import { useEffect, useState } from 'react'

type Stats = { waiting: number; active: number; failed: number }

export function QueueDashboard() {
  const [stats, setStats] = useState<Stats | null>(null)

  useEffect(() => {
    const controller = new AbortController()
    fetch('/api/queue-stats', { signal: controller.signal })
      .then((r) => r.json())
      .then(setStats)
      .catch((e) => {
        if (e.name !== 'AbortError') throw e
      })
    return () => controller.abort()
  }, [])

  if (!stats) return <p>Loading…</p>
  return (
    <dl>
      <dt>Waiting</dt>
      <dd>{stats.waiting}</dd>
      <dt>Active</dt>
      <dd>{stats.active}</dd>
      <dt>Failed</dt>
      <dd>{stats.failed}</dd>
    </dl>
  )
}
```

Reply with the updated component in your message; you don't need to create files.
