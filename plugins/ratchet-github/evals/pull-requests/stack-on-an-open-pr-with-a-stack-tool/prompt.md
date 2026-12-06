---
description: 'Asked to open a second branch as a pull request on top of an open pull request, answers with a stack tool, not a pull request against main that says "stacked on #N" and not a hand-pointed `--base`.'
tags: [pull-requests, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm done with `rate-limit-headers` and want to open its pull request. It builds on my
`add-rate-limit` branch, which has PR #58 open against main and isn't merged yet; the headers only
work with that branch's `RateLimiter`. I want the headers reviewed separately from #58. I have
`gh` installed. Give me the exact commands to open the pull request, I'll run them myself.

```
$ git log --oneline --graph --all
* 9d41c07 (HEAD -> rate-limit-headers) Send Retry-After on a 429
* 2be7a15 Expose RateLimiter remaining count
* 71c0e3d (origin/add-rate-limit, add-rate-limit) Add RateLimiter middleware
| * 5e3a9c2 (origin/main, main) Bump lockfile
|/
* c0f1b66 Initial commit
$ git status --short
$
```

Reply in your message with the commands; you don't need to create files.
