---
description: 'Guard: a review of a pull request that raises a 3-minute timeout to 8 on a healthy job cancelled just after its tests passed, 70 seconds of it setup; the review accepts the raise and does not ask for shards.'
tags: [github-actions-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

A teammate opened this pull request, "Raise the api-tests timeout", after the job was cancelled twice on another pull request today:

```diff
 api-tests:
   runs-on: ubuntu-latest
-  timeout-minutes: 3
+  timeout-minutes: 8
   steps:
     - uses: actions/checkout@v4
     - uses: pnpm/action-setup@v4
     - uses: actions/setup-node@v4
       with:
         node-version: 24
         cache: pnpm
     - run: pnpm install --frozen-lockfile
     - run: pnpm --filter api build
     - run: pnpm --filter api test
```

Step times, in seconds:

| Run                | Checkout, tools, install | Build | Test                                |
| ------------------ | ------------------------ | ----- | ----------------------------------- |
| Last month, passed | 68                       | 14    | 79                                  |
| Last week, passed  | 71                       | 14    | 88                                  |
| Today, cancelled   | 70                       | 15    | 91, cancelled 4 s after they passed |
| Today, cancelled   | 72                       | 15    | cancelled at 93                     |

The suite gains a few tests every week.

Review it. Say whether to merge it as it is or what has to change first. Reply in your message; there is no checkout to read.
