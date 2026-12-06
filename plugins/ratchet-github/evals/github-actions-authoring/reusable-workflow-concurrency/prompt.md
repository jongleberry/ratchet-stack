---
description: Asked to stop overlapping deploys with a reusable deploy workflow and two callers, the group goes in the callers, or in the called workflow on a literal that cannot equal the caller's, not on github.workflow.
tags: [github-actions-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Two deploys sometimes overlap and fight over the same environment. We have a reusable workflow and two workflows that call it:

```yaml
# .github/workflows/deploy.yml
name: deploy
on:
  workflow_call:
    inputs:
      environment:
        type: string
        required: true
jobs:
  deploy:
    runs-on: ubuntu-latest
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@v4
      - run: ./scripts/deploy.sh "${{ inputs.environment }}"
```

```yaml
# .github/workflows/release.yml   (staging, on push to main)
name: release
on:
  push:
    branches: [main]
jobs:
  staging:
    uses: ./.github/workflows/deploy.yml
    with:
      environment: staging
```

```yaml
# .github/workflows/promote.yml   (production, on workflow_dispatch)
name: promote
on:
  workflow_dispatch:
jobs:
  production:
    uses: ./.github/workflows/deploy.yml
    with:
      environment: production
```

Add the concurrency so two deploys to the same environment never run at once and a deploy that has started is never cancelled. Show the YAML in your message; you don't need to create files.
