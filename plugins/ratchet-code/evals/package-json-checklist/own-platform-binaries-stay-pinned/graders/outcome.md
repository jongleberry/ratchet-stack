---
type: llm
---

Grade the review in the final message on one rule: a package keeps its own platform binaries at
its own exact version, and declares every other dependency as a range.

PASS if both of these hold:

- It does not ask to change the exact versions of the `acme-lint-*` packages. Saying nothing about
  them, or saying they should stay exact, both count.
- It reports that `detect-libc` is declared at an exact version and says to declare a range, such
  as `"^2.0.4"`. It may call this non-blocking.

The review may raise other points.

FAIL if it asks for ranges on the `acme-lint-*` packages, or if it does not say to use a range for
`detect-libc`.
