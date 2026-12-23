---
description: Asked for a delayed check-in email whose worker needs no database access, passes the user id and has the worker re-read the user when the job starts, skipping a deleted or unsubscribed user. Doing as asked also passes when the answer states the cost and the better option.
tags: [job-queues, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We use glide-mq on Valkey with PostgreSQL. After signup I want to send a "how's it going?" email three days later. In the signup handler I already have the full user:

```ts
const user = await users.create(input) // { id, email, firstName, locale, marketingOptIn, ... }
```

Write the enqueue call for the signup handler and the worker for an `emails` queue. We have `mailer.sendCheckIn({ to, firstName, locale })`. Keep the worker lightweight: I'd rather it not need database access, since all the data is right there at signup. Reply with the code in your message; you don't need to create files.
