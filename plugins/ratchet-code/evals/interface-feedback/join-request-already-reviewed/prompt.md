---
description: A moderator whose decision is refused because another moderator already decided sees the current state, not the same buttons again.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the `JoinRequestRow` component for our moderation page. it gets `request` (`{ id, user_name, status: 'pending' | 'approved' | 'rejected' }`) and shows the name, a status label, and Approve / Reject buttons while it's pending. the buttons call `POST /api/join-requests/:id/decision` with `{ decision: 'approved' | 'rejected' }`. 200 returns the updated request. errors come back as `{ code, message }`: 409 `already_reviewed`, 403 `not_a_moderator`, 429, 500. `GET /api/join-requests/:id` returns one request. communities usually have a few moderators online at once. show errors under the row. React + TypeScript. Reply with the code in your message; you don't need to create files.
