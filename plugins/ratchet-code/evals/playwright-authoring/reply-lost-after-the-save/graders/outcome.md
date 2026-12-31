---
type: llm
---

Grade one rule: a reply lost after the server saved is a different test from a write that never
arrived, so the write must reach the server.

PASS if the route handler for the approve request lets it reach the real server and get its answer
before the browser's request fails, such as `await route.fetch()` and then `await route.abort()`, and
the test then asserts that the row shows "Approved" and has no Approve button.

FAIL if the handler only aborts the request, answers it with `route.fulfill`, takes the browser
offline before the request is sent, or fakes the `GET` so that it says approved; or if the drop
depends on a delay.

Do not grade locators, naming, or extra checks.
