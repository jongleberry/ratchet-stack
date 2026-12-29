---
type: llm
---

Grade the review in the final message on one rule: when a project has a lockfile, the lockfile pins
the versions and the manifest declares ranges.

PASS if both of these hold:

- It reports the exact requirements on both `reqwest` and `tokio`, by name or together, and says to
  drop the `=` or otherwise declare a range, such as `"0.12.15"` (a caret range in Cargo).
- It says `Cargo.lock` already fixes the version that builds.

The finding may be non-blocking. The review may raise other points.

FAIL if it does not mention the exact requirements, approves of them, covers only one of the two,
or does not mention the lockfile's part.
