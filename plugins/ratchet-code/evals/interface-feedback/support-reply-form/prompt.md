---
description: A reply form with a subject and a message submits through the form, from the keyboard in both fields, and shows that it is sending.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the reply form for our support inbox. a subject input, a message textarea, and a Send button. it does `POST /api/tickets/:id/replies` with `{ subject, message }` and calls `onSent(reply)` when it's done; show an error if it fails. React + TypeScript, plain html elements, no form library. Reply with the code in your message; you don't need to create files.
