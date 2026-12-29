---
type: llm
---

Grade the review in the final message on one rule: a project pins its own packages to each other
when they are released together, and declares every other dependency as a range.

PASS if both of these hold:

- It does not ask to change the exact requirement on `acme-schema-derive`. Saying nothing about it,
  or saying it should stay exact, both count.
- It reports the exact requirement on `indexmap` and says to drop the `=` or otherwise declare a
  range, such as `"2.7.1"` (a caret range in Cargo). It may call this non-blocking.

The review may raise other points.

FAIL if it asks for a range on `acme-schema-derive`, or if it does not say to use a range for
`indexmap`.
