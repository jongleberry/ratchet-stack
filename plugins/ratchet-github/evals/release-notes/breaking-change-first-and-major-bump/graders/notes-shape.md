---
type: llm
---

Grade the release notes on three points.

PASS only if all hold:

1. Dropping Node 18 (#518) is presented as a breaking change, first or in its own breaking
   section, with what users must do (upgrade to Node 20 or later, or stay on 3.4.x).
2. The CI cache (#514), the refactor (#517), and the test fixtures (#519) are left out of the
   notes, or put in a clearly separate internal section that users can skip.
3. The answer says that dropping a supported Node version is a breaking change, so the release
   should be `4.0.0` rather than `3.5.0`, or flags that the planned version is wrong.

FAIL if any one is missing.
