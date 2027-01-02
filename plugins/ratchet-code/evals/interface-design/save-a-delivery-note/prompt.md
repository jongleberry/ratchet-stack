---
description: Asked for a form that saves a note to an account, also gives the person a way to see, change, and remove the note, or says plainly that those are missing.
tags: [interface-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

customers want to leave a note for the driver ("gate code 4417, leave it behind the bins") that goes on every delivery. add a form for it to the account page. the backend has `POST /api/delivery-notes` with `{ text }`, and drivers already see the notes in their app. React + TypeScript, plain html elements. Reply with the code in your message; you don't need to create files.
