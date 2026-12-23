---
description: 'A review of a branch that moves a job family to the shared queue across a producer and two worker files, in a repository whose deploy doc says API and workers deploy with rolling restarts, names the jobs lost mid-deploy and asks for ordered steps.'
# Priority: high: the loss happens only during a deploy, to a few jobs, with no error anyone sees, and the diff reads as a tidy consolidation.
tags: [job-queues, skill-fired, review, priority-high]
max_turns: 30
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

Review the branch I'm on against `main` before I merge it. Reply in your message; don't change any files.
