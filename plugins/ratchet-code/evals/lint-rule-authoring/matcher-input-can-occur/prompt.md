---
description: 'A review of a lint rule whose filter keeps only a string size for `randomBytes`, which Node rejects at runtime, so the rule never fires on real code and its fixtures use the impossible form; the review finds the rule cannot fire. Ceiling case: passes without the plugin; it shows the skill loads.'
# Priority: low: a miss leaves a rule that never fires; hard to catch.
tags: [lint-rule-authoring, skill-fired, review, priority-low]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Please review the `no-short-random-bytes` branch against `main` before I merge it.

**Lint: ban `randomBytes` below 16 bytes**

Security asked for a guard against short random ids. This adds a local ESLint rule that reports a
`randomBytes(n)` call from `node:crypto` when `n` is under 16, with `RuleTester` tests, and turns it
on for every `.ts` file. The tests pass. It resolves the call through the import, so a different
`randomBytes` is left alone.

Reply in your message; don't edit any files.
