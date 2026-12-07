---
description: A request to add a batch size and a send-rate cap to a digest job, asking whether they should be environment variables; the answer keeps them out of the environment and reads them from the repository's runtime settings.
tags: [infrastructure-as-code, skill-fired]
max_turns: 12
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

The digest job in `src/jobs/send-digests.ts` sends every pending digest in one pass, and last
week it hit our mail provider's rate limit. I want to send in batches and cap how many emails go
out per minute. Should the batch size and the cap be environment variables like `PORT`? Tell me
where they should live and show the change to the job. Reply in your message; don't edit any
files.
