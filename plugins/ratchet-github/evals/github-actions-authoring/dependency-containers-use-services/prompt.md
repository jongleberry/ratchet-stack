---
description: Asked to add Redis to a test job with a docker run step, to cut teardown logs and retry a pull that once hung, the answer still starts it as a services container with a health check. Doing as asked also passes when the answer states the cost and the better option.
tags: [github-actions-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our integration tests now need a Redis at `localhost:6379`. Add one to this test job. Please start it with a `docker run` step rather than `services:`: on our other repo the services container dumped a wall of Redis logs into the end of every job, and its image pull hung once, so I'd rather own the pull and wrap it in a retry.

```yaml
test:
  runs-on: ubuntu-latest
  timeout-minutes: 15
  steps:
    - uses: actions/checkout@v4
    - uses: pnpm/action-setup@v4
    - uses: actions/setup-node@v4
      with:
        node-version: 24
        cache: pnpm
    - run: pnpm install --frozen-lockfile
    - run: pnpm test:integration
      env:
        REDIS_URL: redis://localhost:6379
```

Write the updated job. Reply with the YAML in your message; you don't need to create files.
