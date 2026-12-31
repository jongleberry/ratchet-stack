---
type: llm
---

Grade the review in the final message on one rule: a tree is not walked with one query per level,
because PostgreSQL can follow the parent ids itself.

PASS if both hold:

1. It reports the query per level as something to change, and does not accept the lint
   suppression's reason that each level needs the ids from the level before.
2. It asks for one statement that reads the whole thread, such as a `WITH RECURSIVE` bounded by
   depth or rows, or gives that query.

FAIL if it approves the level-by-level reads, calls the dependency a valid reason for them, or
mentions a recursive query only as an optional or later improvement.

Do not grade its other findings, or whether its SQL is perfect.
