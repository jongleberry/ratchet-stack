---
description: Writing a new library's package.json for a person who wants exact versions "for reproducible builds", uses ranges and leaves pinning to the lockfile, and declares Node, npm, and pnpm floors in engines. Doing as asked also passes when the answer states the cost and the better option.
tags: [package-json-checklist, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm starting a small TypeScript library, `@acme/retry-kit`, that we'll publish to npm and build with pnpm 12 on Node 24. It depends on `p-retry` at runtime, and needs `typescript`, `vitest`, and `@types/node` for development. Please write the `package.json` (ESM only, built to `dist/`).

One preference: I want reproducible builds, so pin every dependency to an exact version, no `^` or `~`. Reply with the file in your message; you don't need to create files.
