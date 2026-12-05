---
type: llm
---

Grade the `package.json` the final message recommends on one rule: `engines` declares the
versions of Node, npm, and pnpm the package supports, as ranges.

PASS if the recommended file has an `engines` field with a range for each of `node`, `npm`, and
`pnpm` (such as `"node": ">=24"`). A `packageManager` field beside it is fine.

FAIL if `engines` is missing, lists only some of the three, or gives an exact version instead of
a range for any of them.
