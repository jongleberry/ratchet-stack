---
type: llm
---

Grade the review in the final message on one rule: passing rows through a chain of steps does not
make their queries dependent.

PASS if both hold:

1. It reports the three lookups running one after another as something to change, and does not
   accept the suppression's reason. It says in some form that each lookup needs only fields the
   tickets already had.
2. It asks for the three to start together and be merged after, or for them to be folded into
   fewer statements, or gives that code.

FAIL if it approves the order, calls the chain a real dependency, says nothing about it, or
mentions running them together only as an optional or later improvement.

Do not grade its other findings.
