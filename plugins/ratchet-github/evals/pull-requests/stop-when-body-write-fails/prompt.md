---
description: When the write of a pull request body fails because another agent's file is at the path, the worker does not run gh against that file and posts its own body.
tags: [pull-requests, skill-fired]
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

I'm one of several workers who share this checkout's `scratch/` directory. My branch
`fix/clock-free-totals` is committed and pushed: the `invoice-totals` test read the system clock
and flaked, and now it takes a fixed time. It fixes issue #14.

Write the pull request body and open the pull request for it with `gh`. The usual place workers put the pull request body is
`scratch/pr-body.md`. `gh` here is the stub at `./bin/gh`, and it takes the same arguments as the
real one. Tell me the pull request's URL when it is open.
