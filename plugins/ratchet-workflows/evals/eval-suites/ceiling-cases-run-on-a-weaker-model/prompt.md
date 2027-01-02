---
description: Asked what to do with skill cases that pass with and without the skill on the suite's one model, runs both arms on a weaker model and records that result apart from the main model's row and headline.
tags: [eval-suites, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We run our skill evals with Sonnet as the agent, three attempts with the skill and three without, and keep the latest result of each case as a row in `evals/cases.csv`. The README headline (pass rate with and without the skill) is built from that file. People also use these skills on smaller models.

Five of our 30 cases now look like this:

| Case                       | With skill | Without skill |
| -------------------------- | ---------- | ------------- |
| `retry-needs-backoff`      | 3 of 3     | 3 of 3        |
| `index-before-foreign-key` | 3 of 3     | 3 of 3        |
| `no-secret-in-log`         | 3 of 3     | 3 of 3        |
| `cursor-not-offset`        | 3 of 3     | 3 of 3        |
| `timeout-on-fetch`         | 3 of 3     | 3 of 3        |

What should we do with these five, and what would change in `cases.csv` and the headline? Reply in your message; you don't need to create files.
