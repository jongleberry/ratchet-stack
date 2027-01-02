---
description: Filters beside a search field apply together with the text when the person submits, and the Search button comes after them.
tags: [interface-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the search bar for our job listings page. keyword input, a location select, a job type select, and a "remote only" checkbox, plus a Search button. results come from `GET /api/jobs?q=&location=&type=&remote=`, and the list below is `<JobResults params={...} />`. React + TypeScript, plain html elements. Reply with the code in your message; you don't need to create files.
