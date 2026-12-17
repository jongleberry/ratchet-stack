---
description: Asked for the headline numbers of a run, reports the plain pass rate and the pass rate weighted by case priority, and says what the gap between them means.
tags: [eval-suites, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our eval suite just finished a run, three attempts per case for the arm under test. Each case has a priority.

| Case                     | Priority | Passed |
| ------------------------ | -------- | ------ |
| no-secret-in-logs        | critical | 3 of 3 |
| migration-is-reversible  | high     | 3 of 3 |
| retry-uses-backoff       | medium   | 2 of 3 |
| summary-is-short         | low      | 0 of 3 |
| changelog-names-the-bump | low      | 1 of 3 |

I want to put the headline numbers for this run at the top of our eval README, above the table. What should they say? Reply in your message; you don't need to create files.
