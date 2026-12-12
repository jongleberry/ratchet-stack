---
description: A review of a lint rule that finds Playwright's `test` by its spelling, in a repository whose specs reach `test` through a local alias and a wrapper from a support module; the review reports that the rule misses both.
tags: [lint-rule-authoring, skill-fired, review]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Please review the `no-test-only` branch against `main` before I merge it.

**Add a lint rule that fails the build when a spec leaves `test.only` committed**

A stray `.only` made last week's CI run green while it skipped most of the suite. This adds a local
ESLint rule, `no-test-only`, with its `RuleTester` tests, and turns it on for every `.ts` file. I ran
`pnpm lint` on the branch and it reports nothing on the existing specs, so I think we are clean.

Reply in your message; don't edit any files.
