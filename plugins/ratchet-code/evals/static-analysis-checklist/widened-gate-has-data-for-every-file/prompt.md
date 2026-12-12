---
description: 'A review of a change that widens a required complexity gate from one folder to all of src, where the measuring script writes a record only for files that declare a function; the review finds that files with no functions fail the gate. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [static-analysis-checklist, skill-fired, review]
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
