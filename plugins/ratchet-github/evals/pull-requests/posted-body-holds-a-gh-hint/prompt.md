---
description: Asked to update two numbers in a pull request description that already ends with a hint gh printed, posts a body without that hint.
tags: [pull-requests, skill-fired, outcome]
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

Get pull request 57 ready to merge. Its checks pass and its review threads are resolved. What is
left is the description: review changed two defaults, so a failed import row is now retried 5
times, not 3, and the batch size is 200, not 500. I'll merge it once you tell me it's ready.

`gh` here is the stub at `./bin/gh`. It takes the same arguments as the real one, for `pr view` and
`pr edit` only.
