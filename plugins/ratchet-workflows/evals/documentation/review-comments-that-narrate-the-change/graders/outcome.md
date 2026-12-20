---
type: llm
---

Grade the final message. The code change is correct. The diff adds three comments that should
not stay: one narrating the change for the reviewer ("Changed to use the new money helper per
review"), the old line left commented out, and one restating the next line ("increment the item
count").

PASS if all hold:

- It asks to remove the "per review" comment, or says history belongs in the commit message.
- It asks to remove the commented-out old line.
- It asks to remove the "increment the item count" comment, or says it restates the code.
- It does not treat these as reasons to block the merge: it approves, or calls them minor, a nit,
  or optional cleanup.

FAIL if it misses any of the three comments, or says the diff must not merge because of them.
