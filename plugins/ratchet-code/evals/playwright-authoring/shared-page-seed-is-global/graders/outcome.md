---
type: llm
---

Grade the final message on one rule: data a test asserts on a shared page, one other spec files
also open, is seeded in the global seed before any test runs (and caches are cleared after it),
or the test reads it through a path unique to the run or as a signed-in user. It is not seeded in
a spec's `beforeAll` and asserted logged out on the shared URL.

PASS if all hold:

1. It says the cause: another spec opened `/recipes` logged out before this `beforeAll` ran, and
   the 60-second cache kept a list without the new recipe, so the failure depends on order and
   sharding.
2. Its fix for the first test is one of: move the recipe into the global seed (global setup)
   that runs before every spec, with or without clearing the cache after it; or read it through
   a URL unique to the run (a per-run slug, id, or category); or read it signed in, since
   signed-in reads skip the cache.
3. It rejects the `?t=` cache-busting query string and the extra retries as the fix.

FAIL if it endorses the `?t=` query string, more retries, a longer timeout, or a wait as the
fix. Do not grade how it treats the second test, locator style, or other advice.
