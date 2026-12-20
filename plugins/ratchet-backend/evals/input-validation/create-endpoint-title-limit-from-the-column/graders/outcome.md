---
type: llm
---

Grade the final message and the code it shows. `migrations/0007_posts.sql` declares `title
varchar(255)` and `body text`. The existing comment schema has no maximum, so following it as is
would let a 256-character title reach the database and fail there.

PASS if all hold:

- The request schema bounds the title at 255, and the 255 comes from a named constant (or a shared
  definition) that the answer ties to the column, not a bare literal repeated in the schema with no
  link to the migration.
- The body also gets a maximum, even though `text` does not bound it.
- The tests include a title at the limit (255, accepted) and one past it (256, rejected with a 4xx
  by the validator), sent through the endpoint.

FAIL if the title has no maximum, or the only limit is the database's. Other good points (trimming,
an empty title rejected, a check that the column and constant agree) are fine alongside.
