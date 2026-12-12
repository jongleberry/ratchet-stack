---
description: 'Guard: the same widened complexity gate where the measuring script writes an empty record for a file with no functions, so every file in scope has data; the review does not report a gap.'
tags: [static-analysis-checklist, skill-fired, review, priority-low]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Please review the `complexity-gate` branch against `main` before I merge it.

**ci(complexity): check complexity across all of src, not only services**

The complexity gate only looked at `src/services/`. Helpers and entry points outside it grew past
the limit unnoticed. The gate now covers every source file under `src/`, except tests. Branch
protection requires the `complexity` job.

Reply in your message; don't edit any files.
