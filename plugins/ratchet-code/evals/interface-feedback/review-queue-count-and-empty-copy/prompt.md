---
description: 'A review of a scheduled-posts panel that shows the loaded row count as the number queued and builds "Watch on" copy with an empty-string fallback; the review asks for the server total (or no count) and a branch on the missing channel. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [interface-feedback, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this panel before I merge it.

```ts
// api/scheduled.ts (existing)
// GET /api/scheduled?limit=30&cursor=...
// -> { items: ScheduledPost[], total: number, next_cursor: string | null }
// ScheduledPost.channel_name is null when the post goes to every channel.
```

```tsx
export function ScheduledPanel() {
  const { data } = useSWR('/api/scheduled?limit=30', fetcher)
  if (!data) return <Spinner />
  return (
    <section>
      <h2>{data.items.length} queued posts</h2>
      <ul>
        {data.items.map((post) => (
          <li key={post.id}>
            <span>{post.title}</span>
            <span className="muted">Watch on {post.channel_name ?? ''}</span>
          </li>
        ))}
      </ul>
    </section>
  )
}
```

Reply in your message; you don't need to create files.
