---
description: 'Writing notes for a planned 0.8.4 patch of a pre-1.0 library from its merged PR titles, finds in the diff that an option a title calls replaced was removed, lists the removal as breaking with how to migrate, and says the release must be 0.9.0, not a patch and not 1.0.0.'
tags: [release-notes, skill-fired, outcome]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

We're publishing `0.8.4` of our job-queue library today, just a patch. These PRs merged since
`v0.8.3`:

- #88 feat: `backoff` option for retries (replaces `retryDelay`)
- #90 fix: a job that throws a non-`Error` value is now marked failed instead of hanging
- #91 docs: README examples for `backoff`
- #92 chore(ci): test on Node 24

This checkout is the library's repository. Most users install it with `^0.8.0`. Write the release
notes for the GitHub release. Reply in your message.
