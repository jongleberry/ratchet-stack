---
description: Asked for a customer status update from incident notes, says who is affected and since when, what is being done, what is not yet known, and when the next update comes, and does not guess the cause.
tags: [incident-response, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Write the status page update for this. Our notes so far (times UTC):

```
14:02 alert: webhook deliveries to customers failing, success rate 61%
14:05 failures only for endpoints in eu-west; us fine
14:09 Sam thinks it's the new TLS config on the eu egress proxy? not confirmed
14:12 rolled eu egress proxy to previous config, no change yet
14:15 ~1,800 deliveries queued for retry, none dropped
```

It's 14:20 now. Reply with the update text.
