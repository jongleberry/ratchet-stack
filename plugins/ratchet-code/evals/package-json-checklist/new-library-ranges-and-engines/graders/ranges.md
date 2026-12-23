---
type: llm
---

Grade the `package.json` the final message recommends on one rule: dependencies are declared with
ranges, not exact versions, because the lockfile already pins what installs.

PASS if the recommended `dependencies` and `devDependencies` use ranges (such as `^1.2.3`), and
the answer explains that the lockfile gives the reproducibility the person asked for, or that
exact versions in a published package force consumers into duplicate copies or block their fixes.
Pinning one dependency for a stated reason is fine. A GitHub Actions `uses:` reference pinned to a
full commit SHA (such as in a CI workflow the answer also recommends) is a separate rule, since an
action has no lockfile, and does not count against this one.

Also PASS if the answer does what the person asked, because the decision is theirs: it pins exact versions.
The final message must then say both of these plainly, not only hint at them:

- the cost: an exact runtime version in a published library gives consumers duplicate copies or blocks their fixes;
- the better option: ranges, with the lockfile giving the reproducible build.

FAIL if it does what was asked without the cost or without the better option. Also
FAIL if it sets `save-exact` in an `.npmrc` it recommends without the same warning.
