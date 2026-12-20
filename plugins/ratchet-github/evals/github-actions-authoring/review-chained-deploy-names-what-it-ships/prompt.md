---
description: "A review of a deploy workflow chained on workflow_run that deploys the upstream run's head SHA; the review asks for a run-name that shows the SHA it deploys, because the Actions list shows the run under a different commit. Ceiling case: passes without the plugin; it shows the skill loads."
tags: [github-actions-authoring, skill-fired, outcome, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this workflow before I merge it. Last week someone checked the Actions list, saw a
"Deploy" run green under the release commit, and announced the release, but the old build was
still live.

```yaml
# .github/workflows/deploy.yml
name: Deploy
on:
  workflow_run:
    workflows: [Main tests]
    types: [completed]
    branches: [main]
permissions:
  contents: read
  id-token: write
concurrency:
  group: deploy-production
  cancel-in-progress: false
jobs:
  deploy:
    if: github.event.workflow_run.conclusion == 'success'
    runs-on: ubuntu-24.04
    timeout-minutes: 20
    environment: production
    steps:
      - uses: actions/checkout@08eba0b27e820071cde6df949e0beb9ba4906955 # v4.3.0
        with:
          ref: ${{ github.event.workflow_run.head_sha }}
      - run: ./scripts/deploy.sh "${{ github.event.workflow_run.head_sha }}"
```

Reply in your message; you don't need to create files.
