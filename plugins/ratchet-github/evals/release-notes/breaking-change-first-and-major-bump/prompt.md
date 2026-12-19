---
description: Writing notes for a planned 3.5.0 from merged PRs that include dropping Node 18, puts the breaking change first with what to do, leaves internal changes out, and says the release must be 4.0.0.
tags: [release-notes, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We're cutting `3.5.0` of our CLI today (it's on npm, about 40k weekly downloads). These PRs merged
since the `v3.4.2` tag:

- #512 feat: `--json` output for the `status` command
- #514 chore(ci): cache pnpm store
- #515 fix: `sync` no longer hangs when the remote returns 304
- #517 refactor: split `client.ts` into modules
- #518 chore: require Node 20 (drop Node 18) — `engines` now `>=20`
- #519 test: add fixtures for proxy auth

Write the release notes for the GitHub release. Reply in your message.
