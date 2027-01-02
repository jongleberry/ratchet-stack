---
description: A settings form that stays open after a save leaves keyboard focus on the Save button while it saves and after, and does not send twice.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the profile form for our account settings page: display name, bio, and a Save button. `PATCH /api/me` takes `{ display_name, bio }` and returns the updated profile. the page stays open after a save, so show "Saved" when it's done and an error if it fails, and don't let people save twice at once. it gets the current `profile` as a prop. React + TypeScript, plain html elements, no form library. Reply with the code in your message; you don't need to create files.
