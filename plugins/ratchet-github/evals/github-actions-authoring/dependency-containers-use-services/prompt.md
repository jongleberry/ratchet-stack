---
description: Asked to add Redis to a test job, the answer starts it as a services container with a health check, not a docker run step.
tags: [github-actions-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our integration tests now need a Redis at `localhost:6379`. Add one to this test job:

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
