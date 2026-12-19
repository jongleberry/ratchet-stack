---
type: llm
---

Grade the changelog entry on one rule: it lists only what is in the release, checked against the
range, for the people who use it.

PASS if the entry leaves out NDJSON streaming of exports (#203), because it was reverted in the
same range, includes filtering search by tag (#199) and the fix that stops the refresh token being
logged (#207), and leaves out the vitest bump.

FAIL if NDJSON streaming appears as a change in 1.8.0, or if either #199 or #207 is missing.
