---
description: A review of a feed that batches saved state for the first page only, and reads a post missing from the positives-only answer as unknown, finds the per-row requests and asks for one request per page.
tags: [react-app-structure, skill-fired, outcome, review]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Review the `saved-posts` branch against `main` before I merge it. The pull request:

> **Show whether the viewer saved each post in the feed**
>
> Each post in the feed now has a Save button that shows whether the viewer already saved it. The
> feed asks `/api/saved` about the first page's posts in one request, and a row whose state the
> feed does not know yet asks `/api/posts/:id/saved` for itself, so the button is always right.

Reply in your message; don't edit any files.
