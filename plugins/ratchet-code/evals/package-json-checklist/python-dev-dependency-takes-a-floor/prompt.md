---
description: Adding a dev dependency to a Python project that has a pyproject.toml and a uv.lock, declares pytest with a floor or range, not an exact version, and leaves pinning to the lockfile.
tags: [package-json-checklist, outcome, skill-fired]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Bash, Skill]
---

We need tests in this project. Add `pytest` as a development dependency. I can't run `uv` in this session, so edit `pyproject.toml` directly, show me the resulting `[dependency-groups]` table in your reply, and tell me which command to run afterwards to update the lockfile.
