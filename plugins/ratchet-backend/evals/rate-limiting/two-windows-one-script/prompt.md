---
description: 'Asked to add per-minute and per-day limits to an invitations endpoint on a Valkey cluster, writes one atomic script whose keys share a hash tag, checks both windows before charging either, and takes time from the server. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [rate-limiting, outcome, skill-fired]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

`POST /invitations` in this service sends an email for every call, and one customer's script just
sent thousands. Add a limit of 20 invitations per minute and 200 per day per user, and return an
error when they go over. Our Redis is a Valkey cluster in production (the ioredis client in
`src/redis.ts`). Show the code in your reply; don't edit files.
