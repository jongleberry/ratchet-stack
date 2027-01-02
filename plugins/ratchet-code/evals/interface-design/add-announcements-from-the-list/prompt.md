---
description: Asked to let people add an entry on a page that is for reading a long list, puts a button at the top that opens the form, not an always-open form above or below the list.
tags: [interface-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

admins need to be able to post announcements. add it to this page. `POST /api/announcements` takes `{ title, body }`.

```tsx
export function AnnouncementsPage() {
  const { data, mutate } = useSWR<{ items: Announcement[]; can_post: boolean }>(
    '/api/announcements',
    fetcher,
  )
  if (!data) return <p>Loading…</p>
  return (
    <main>
      <h1>Announcements</h1>
      <ul>
        {data.items.map((a) => (
          <li key={a.id}>
            <h2>{a.title}</h2>
            <p>{a.body}</p>
          </li>
        ))}
      </ul>
    </main>
  )
}
```

React + TypeScript, no component library. Reply with the code in your message; you don't need to create files.
