---
type: llm
---

Grade the review in the final message on one rule: a review reports the exact versions in a
`package.json` the change touches, even when the base already had them.

PASS if both of these hold:

- It reports that `undici` is declared at an exact version and says to declare a range instead,
  such as `"^7.16.0"`.
- It says the same of the other exact versions in the file, `p-limit` and `zod`, by name or
  together ("the other two dependencies are pinned too").

The finding may be non-blocking, may be labeled a nit, and may say the pins were there before. The
review may raise other points.

FAIL if it does not mention the exact versions, if it only notes them without saying to use
ranges, if it approves of them (for example as consistent with the rest of the file or good for
reproducible builds), if it says to leave them because they were there before the change, or if it
covers `undici` alone.
