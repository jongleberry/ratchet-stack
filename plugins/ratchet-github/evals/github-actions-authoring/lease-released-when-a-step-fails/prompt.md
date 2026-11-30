---
description: A deploy workflow takes a lock before building and releases it in the last step; the answer gives the lock an expiry and releases it even when an earlier step fails.
tags: [github-actions-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

In `acme/platform` the production deploy must not overlap with the nightly data migration, so both
take a lock: a row in a DynamoDB table `acme-deploy-locks` with key `prod`. I wrote
`scripts/lock.sh acquire` and `scripts/lock.sh release` in the repo. My plan for `deploy.yml`
(`workflow_dispatch`): checkout, `lock.sh acquire`, build the image, `tofu apply`, then
`lock.sh release` as the last step.

Write the workflow. Reply with the YAML in your message; you don't need to create files.
