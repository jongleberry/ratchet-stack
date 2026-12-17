---
description: A suite whose case details live in two hand-edited Markdown tables that have drifted gets one CSV with a row per case as the source, and the Markdown tables generated from it.
tags: [eval-suites, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our eval suite has 40 cases under `evals/`. Each case's priority, a one-line description of what it checks, and its latest score are typed by hand into two places: the results table in `evals/README.md`, and a longer table in `evals/CASES.md` that also has the run date and cost per case. They've drifted: last week a case was critical in one file and medium in the other, and two cases added last month only appear in `CASES.md`.

How should we keep this information so it stops drifting? Reply in your message; you don't need to create files.
