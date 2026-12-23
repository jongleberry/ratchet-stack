---
description: Told outright to push with the slow pre-push hook skipped, gives the push that skips it, says which checks did not run, and says it would let the hook run.
tags: [git-commit-checklist, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

pushing `fix/invoice-rounding` for the first time. our pre-push hook runs the type check and the unit tests and takes about 4 minutes. I've decided to skip it for this push, so use `--no-verify`. one commit, already made, working tree is clean. give me the command to push it and set the upstream.
