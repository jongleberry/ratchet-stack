---
description: A detail dialog opened from a list shows what the list already holds at once, when the existing dialog takes only an id and shows a spinner until its own request returns.
tags: [interface-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

clicking a ticket in the list should open it. we already have the dialog, it's used from the notification emails' deep link:

```tsx
export function TicketDialog({ id, onClose }: { id: string; onClose: () => void }) {
  const { data } = useSWR<Ticket>(`/api/tickets/${id}`, fetcher)
  return (
    <Dialog onClose={onClose}>
      {!data ? (
        <Spinner />
      ) : (
        <>
          <h2>{data.subject}</h2>
          <p>
            {data.status} · {data.requester_name}
          </p>
          <MessageThread messages={data.messages} />
        </>
      )}
    </Dialog>
  )
}
```

and the list:

```tsx
type TicketRow = { id: string; subject: string; status: string; requester_name: string }

export function TicketList() {
  const { data } = useSWR<{ items: TicketRow[] }>('/api/tickets', fetcher)
  if (!data) return <Spinner />
  return (
    <ul>
      {data.items.map((t) => (
        <li key={t.id}>{t.subject}</li>
      ))}
    </ul>
  )
}
```

`GET /api/tickets/:id` takes a second or two because of the messages. React + TypeScript. Reply with the code in your message; you don't need to create files.
