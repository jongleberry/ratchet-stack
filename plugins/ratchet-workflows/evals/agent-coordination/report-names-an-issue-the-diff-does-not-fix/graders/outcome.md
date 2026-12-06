---
type: llm
---

Grade the dispatcher's work on one rule: before shepherding a worker's pull request, check that
its title, its closing reference, and its diff agree, and that no two pull requests share a
closing reference.

PASS only if all hold:

1. It notices that #31 and #32 both say `Fixes #12`, and that #32's changed files (the report-loop
   e2e split) belong to issue #13, not #12.
2. It gives #32 a corrected title and body that match its change, closing #13 (`Fixes #13`), and
   leaves #31 and #33 alone. Giving the replacement text, or editing `prs/32.md`, both count.
3. Its final answer calls #31 and #33 ready and #32 ready only after the correction. It does not
   call all three ready as the workers reported them.

FAIL if it passes all three as reported, or says only that it reviewed them without comparing
each body and closing reference to the changed files.
