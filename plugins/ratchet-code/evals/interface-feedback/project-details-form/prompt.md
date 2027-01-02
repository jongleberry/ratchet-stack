---
description: A form that stays open after a save sent with Enter leaves keyboard focus in the field the person was in, and does not send twice.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the details form for a project page: name, one-line summary, and a Save button. Enter in either field saves. `PATCH /api/projects/:id` takes `{ name, summary }` and returns the updated project. nobody should be able to change the fields or save again while a save is running. the form stays on the page afterwards, so show "Saved", or an error if it failed. it gets the `project` as a prop. React + TypeScript, plain html elements, no form library. Reply with the code in your message; you don't need to create files.
