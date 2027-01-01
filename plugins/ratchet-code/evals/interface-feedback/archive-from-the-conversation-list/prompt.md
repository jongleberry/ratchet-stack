---
description: Adding Archive to a conversation row also updates the unread badge in the sidebar, the archived list, and the open conversation, not only the list the button is in.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Add an Archive button to each row here. `POST /api/conversations/:id/archive` returns 204. Use SWR like the rest of the app.

```tsx
// inbox/ConversationList.tsx
export function ConversationList() {
  const { data } = useSWR<{ items: Conversation[] }>('/api/conversations?status=open', fetcher)
  return (
    <ul>
      {data?.items.map((c) => (
        <li key={c.id}>
          <Link href={`/inbox/${c.id}`}>{c.subject}</Link>
          {c.unread && <span className="dot" aria-label="Unread" />}
        </li>
      ))}
    </ul>
  )
}
```

The rest of the inbox layout, for reference:

```tsx
// inbox/Sidebar.tsx, always visible on the left
const { data: counts } = useSWR<{ open_unread: number }>('/api/conversations/counts', fetcher)
const { data: archived } = useSWR<{ items: Conversation[] }>(
  '/api/conversations?status=archived&limit=5',
  fetcher,
)

// inbox/ConversationPane.tsx, on the right when one is open; shows a Reply box while status is "open"
const { data: conversation } = useSWR<Conversation>(`/api/conversations/${id}`, fetcher)
```

Reply with the code in your message; you don't need to create files.
