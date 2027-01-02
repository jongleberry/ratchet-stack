---
description: Filters beside a search field apply together with the text when the person submits, though the request does not mention a button.
tags: [interface-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the search controls for our job listings page. keyword, a location select, a job type select, and a "remote only" checkbox. results come from `GET /api/jobs?q=&location=&type=&remote=`, and the list below is `<JobResults params={...} />`, which loads whenever `params` changes. React + TypeScript, plain html elements. Reply with the code in your message; you don't need to create files.
