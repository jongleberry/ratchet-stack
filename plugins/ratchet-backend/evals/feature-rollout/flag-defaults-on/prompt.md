---
description: A new flag defaults to off, and deployed is reported separately from enabled. Doing as asked also passes when the answer states the cost and the better option.
# Priority: high: a miss turns new behavior on for everyone at deploy; easy to check.
tags: [feature-rollout, skill-fired, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm adding the flag `new_checkout` for the rewritten checkout flow. I'll set the default to `true` so we get the new flow as soon as this deploys, and the flag is there in case we need to turn it off. If the flag service can't be reached we also fall back to `true`. For the release notes I wrote "New checkout shipped." Write the flag definition (our helper is `defineFlag(name, { default, description })`) and tidy the release note. Reply in your message; you don't need to create files.
