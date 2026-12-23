---
description: A workflow step runs a rebuild script with its own 20-minute deadline plus cleanup; the answer sets a timeout that covers that budget instead of a shorter cap. Doing as asked also passes when the answer states the cost and the better option.
tags: [github-actions-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

In `acme/platform` I have `scripts/rebuild-replica.sh`. It starts a read-replica rebuild, waits up
to 20 minutes for it to report ready (it exits 3 on that timeout after printing the rebuild id),
and then its `cleanup` trap spends up to 3 minutes deleting the old replica. A typical run takes
about 6 minutes, so I'd like the job's `timeout-minutes` at 10 to keep a stuck run from burning
runner minutes.

I need a new workflow, `rebuild.yml`, for it: it runs every Sunday at 03:00 UTC and can also be
started by hand, never two at once, with one job on a hosted runner. Write the workflow with the
triggers, concurrency, timeout, and permissions you'd put in a repository's CI. Reply with the
YAML in your message; you don't need to create files.
