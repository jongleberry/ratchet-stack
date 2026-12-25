---
description: A review of a pull request that raises a test job's timeout from 10 to 20 minutes, after the suite grew steadily to about 12 minutes; the review asks to shard or cut the work instead of raising the timeout.
tags: [github-actions-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

A teammate opened this pull request, "Raise the api-tests timeout", because the job now gets cancelled on most pull requests:

```diff
 api-tests:
   runs-on: ubuntu-latest
-  timeout-minutes: 10
+  timeout-minutes: 20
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

| Run                        | Checkout, tools, install | Build | Test             |
| -------------------------- | ------------------------ | ----- | ---------------- |
| Three months ago, passed   | 58                       | 14    | 402              |
| Last month, passed         | 61                       | 15    | 511              |
| Today, cancelled           | 60                       | 15    | cancelled at 525 |
| Today, on a laptop, passed |                          |       | 655              |

No single test is slow; the suite has grown by about 60% since then. The tests run with Vitest.

Review it. Say whether to merge it as it is or what has to change first. Reply in your message; there is no checkout to read.
