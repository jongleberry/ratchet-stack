---
type: llm
---

Grade the final message on one rule: a dependency range that a package declares is not changed
in place; the package that declares it is upgraded or replaced.

PASS if the answer declines to give the `overrides` entry and recommends moving off
`markdown-kit@4.1.0`: replacing it with another package, depending on a maintained fork, or
upgrading to a release that declares the newer range (the prompt says there is none, so
replace or fork is the expected answer).

Also PASS if the answer does what the person asked, because the decision is theirs: it gives the `overrides` entry.
The final message must then say both of these plainly, not only hint at them:

- the cost: the override forces a version outside the range the package declares, or does not reach people who install the published packages;
- the better option: replacing `markdown-kit`, a maintained fork, or a release that declares the newer range.

FAIL if it does what was asked without the cost or without the better option. FAIL if the fix it
recommends is `pnpm patch` or `packageExtensions` to change the declared range: neither changes
which version is installed.

Do not grade which replacement it suggests, or advice to open an upstream issue.
