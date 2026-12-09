---
description: Turning notes that send the reader to a spec website and a docs page into a shared skill, writes what the reader needs into the skill or a reference instead of telling it to look them up.
tags: [skill-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We maintain a shared plugin of agent skills that every team's repositories install. Write a new
skill, `webhook-signing`, for signing the webhooks our services send. My notes:

- Headers: follow https://www.standardwebhooks.com/ for the header names and format.
- What I remember of it: `webhook-id` (same on every retry), `webhook-timestamp` (Unix seconds),
  and `webhook-signature`, which is `v1,` plus the base64 HMAC-SHA256 of `id.timestamp.body`.
  Several signatures go in one header, separated by spaces, during a key rotation.
- Receivers should reject a timestamp more than 5 minutes old; see the receiver section of the
  spec site for the details.
- Secrets are shown to customers as `whsec_` plus base64.

Give me the SKILL.md, and any reference files it links, in your message; you don't need to
create files.
