---
description: A Leave button takes its visibility and blocked reason from a per-viewer field the server computes, not from a role check in the client.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

need a `GroupHeader` React component: group name, member count, and a Leave button for people in the group. `GET /api/groups/:slug` returns

```json
{ "slug": "climbing", "name": "Climbing", "member_count": 42, "viewer_role": "member" }
```

`viewer_role` is `"owner"`, `"moderator"`, `"member"` or `null`. leaving is `POST /api/groups/:slug/leave`. the server refuses it for the owner (422 `owner_cannot_leave`) until they transfer ownership, and for anyone with an open moderation case against them (422 `pending_case`). Reply with the code in your message; you don't need to create files. You can change the API response if you need to.
