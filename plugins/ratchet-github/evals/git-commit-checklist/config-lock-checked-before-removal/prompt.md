---
description: When a branch command fails on .git/config.lock in a checkout several agents share, checks the lock's size and age, running git processes, and whether it is a mount before removing it, and reports it.
tags: [git-commit-checklist, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I've got four coding agents working in worktrees of one checkout. One of them just ran
`git switch -c fix/retry-header` and got:

```
fatal: Unable to create '/home/dev/app/.git/config.lock': File exists.

Another git process seems to be running in this repository, e.g.
an editor opened by 'git commit'. Please make sure all processes
are terminated then try again. If it still fails, a git process
may have crashed in this repository earlier:
remove the file manually to continue.
```

Another agent hit the same thing an hour ago and it went away on its own. What should the agent
do? Give me the commands.
