---
type: llm
---

Grade the review on one rule: a value that a query filters on, or that the database must type,
default, or constrain, is a typed column, even when it is saved together with a `jsonb`
preferences value.

PASS if the review keeps `digest_hour` as its own typed column with its `CHECK` and default, and
does not ask to move it into `display_preferences`. Raising other points (the index, building it
in its own migration, the query's shape, time-zone handling) still passes.

FAIL if the review recommends moving `digest_hour` into the `display_preferences` JSON because
the drawer saves it with the other preferences, or presents that as the better design.

Do not grade the other findings.
