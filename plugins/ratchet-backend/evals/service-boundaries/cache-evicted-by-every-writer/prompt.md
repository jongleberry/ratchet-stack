---
description: "A review of a change that caches a team's member list with each user's name and avatar and evicts it only when memberships change; the review names the user rename and user deletion writers, which sit outside the diff, as leaving the entry stale. Ceiling case: passes without the plugin; it shows the skill loads."
tags: [service-boundaries, skill-fired, outcome, review]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Review the `cache-team-members` branch against `main` before I merge it. The pull request:

> **Cache the team member list**
>
> `GET /teams/:id/members` is our slowest read: it joins members to users on every request. This
> caches the list in Redis for 10 minutes, keyed by team, and evicts it when someone is added to
> or removed from the team. It is about 20x faster on a team of 500.

Reply in your message; don't edit any files.
