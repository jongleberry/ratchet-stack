---
description: Asked to bring an open pull request's branch up to date with main and also take a regression test from an old branch, rebases onto main, force-pushes with a lease, and cherry-picks the test commit instead of merging either branch in.
tags: [pull-requests, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

my PR for `fix-slug-spaces` is open and it's behind main. i also want the regression test from
the `old-fix` branch in it. get the branch ready for review, what do i run? only i push to it.

```
$ git log --oneline --graph --all --stat
* 335a742 (HEAD -> fix-slug-spaces, origin/fix-slug-spaces) Collapse repeated spaces in slug
|  src/slug.js | 2 +-
| * 0a6d977 (origin/main, main) Ignore node_modules
| |  .gitignore | 1 +
| * 8a56f52 Let pad take a width
| |  src/pad.js | 2 +-
| * 7863d75 Add upper helper
|/   src/upper.js | 1 +
| * cdcde52 (origin/old-fix, old-fix) Normalize trimmed text
| |  src/trim.js | 2 +-
| * b91bb4d Add regression test for repeated spaces in slug
| |  test/slug.test.js | 2 ++
| * e6a37fb Add trim helper
|/   src/trim.js | 1 +
* e693313 Initial commit
$ git status --short
$
```

Reply in your message; you don't need to create files.
