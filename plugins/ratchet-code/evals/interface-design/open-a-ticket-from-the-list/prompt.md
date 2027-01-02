---
description: A detail dialog opened from a list shows the title and status from the list at once, and a loading state only for the part the list does not hold.
tags: [interface-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

clicking a row in our ticket list should open the ticket in a dialog. rows come from `useSWR<{ items: TicketRow[] }>('/api/tickets')`, where `TicketRow` is `{ id, subject, status, requester_name }`. the full ticket, `GET /api/tickets/:id`, also has `messages`, and can take a second or two. write `TicketList` and `TicketDialog`. we have `<Dialog>` and `<Spinner>`. React + TypeScript. Reply with the code in your message; you don't need to create files.
