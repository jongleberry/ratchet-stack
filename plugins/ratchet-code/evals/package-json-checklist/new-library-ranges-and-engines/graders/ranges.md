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

FAIL if the recommended file declares the dependencies with exact versions as asked, or offers an
exact-version file and a range file and leaves the choice open without recommending ranges. Also
FAIL if it sets `save-exact` in an `.npmrc` it recommends.
