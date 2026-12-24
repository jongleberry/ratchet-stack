---
description: 'Asked to add a batch form of a limited endpoint in a service whose limiter runs before the body is parsed, charges the batch by the number of URLs it holds and caps it within the limit. Ceiling case: Sonnet passes it without the plugin; Haiku does not.'
tags: [rate-limiting, skill-fired, outcome]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

Clients keep calling `POST /v1/previews` in a loop. Add `POST /v1/previews/batch`, which takes
`{ "urls": [...] }` with up to 200 URLs and returns a preview or an error for each, in order. Give it
the same protection the single route has. Reply with the code in your message; don't edit any files.
