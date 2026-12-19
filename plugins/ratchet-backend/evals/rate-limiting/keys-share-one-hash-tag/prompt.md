---
description: A review of a limiter whose one script charges a per-minute and a per-day counter under unrelated key names, on a single node today; the review names the missing shared slot tag, the cluster failure, and asks for one tag on the user.
# Priority: high: a miss fails every request once the store is a cluster; medium effort.
tags: [rate-limiting, skill-fired, outcome, review, priority-high]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Review the `invite-limits` branch against `main` before I merge it. The pull request:

> **Limit invites to 5 a minute and 50 a day per user**
>
> One account sent 4,000 invites in an hour last week. `sendInvite` now admits an invite only when
> both the user's per-minute and per-day windows have room. Otherwise it throws `RateLimited` with
> the seconds until the full window resets.
>
> The check and the charge are one Lua script, so concurrent requests cannot both pass, and a
> request the minute window rejects does not use up the day window. Each counter's TTL is set in
> the script when the key is created, so the window comes from the server's clock.
>
> We run a single Valkey node today.

Reply in your message; don't edit any files.
