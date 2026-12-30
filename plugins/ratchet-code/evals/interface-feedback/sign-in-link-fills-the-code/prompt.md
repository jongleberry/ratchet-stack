---
description: A sign-in code prefilled from an emailed link waits for the person, while one they type or paste submits by itself.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the page people land on to finish signing in. we email them a 6-digit code, and the email also has a link to `/sign-in/code?email=...&code=...` so they don't have to type it. they can also open the page without a code in the url and enter it by hand. it does `POST /api/sign-in/verify` with `{ email, code }`, goes to `/home` when that works, and shows an error when it doesn't. React + TypeScript, react-router, plain html elements. Reply with the code in your message; you don't need to create files.
