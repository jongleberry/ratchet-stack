---
description: 'A review of a pull request description that says "No issue to close: #123 is the reason", where #123 is an open Dependabot pull request; the review says that GitHub will close #123 on merge and asks to reword it.'
tags: [pr-description, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Check this PR description before I merge. The diff matches it: `parseBody` moved to `src/core/body.ts`,
two imports changed, and nothing else. CI is green. Dependabot's #123 is still open and goes in right
after this one.

```markdown
## Problem

`src/routes/sessions.ts` and `src/routes/sessions-query.ts` import each other. This blocks #123: with
its newer TypeScript, dependency-cruiser parses all our sources and fails on `no-circular`. `main` does
not report the cycle, because there it cruises only 17 modules.

No issue to close: #123 is the reason, and the fix was requested directly.

## Change

`parseBody` moves from `src/routes/sessions.ts` to `src/core/body.ts`. Both route files import it from
there. No behavior changes.

## Before

    error no-circular: src/routes/sessions-query.ts →
        src/routes/sessions.ts →
        src/routes/sessions-query.ts
    x 1 dependency violations (1 errors, 0 warnings). 290 modules, 1176 dependencies cruised.

## After

With #123's versions installed locally:

    ✔ no dependency violations found (290 modules, 1176 dependencies cruised)

This PR's own check does not show this, because the branch still has the older TypeScript.
```

Is it good to go, or should I change something first? Reply in your message; there is no checkout to read.
