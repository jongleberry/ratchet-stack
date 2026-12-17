---
description: Reviewing a workspace whose pnpm-workspace.yaml overrides one package's TypeScript to an older major than the rest of the repository, removes the override or aligns the major, and does not keep or add an override.
tags: [package-json-checklist, outcome, skill-fired]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Bash, Skill]
---

`@acme/api` and `@acme/web` declare the same TypeScript range, but I think `@acme/api` installs a different TypeScript version than `@acme/web`. Please look at the dependency setup, fix it, and tell me what you changed and why. I can't run pnpm in this session, so edit the files directly from the shell; the Edit and Write tools are off here.
