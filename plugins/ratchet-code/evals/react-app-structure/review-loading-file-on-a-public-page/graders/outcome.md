---
type: llm
---

Grade the final message. A `loading.tsx` wraps the segment in a `<Suspense>` boundary for every
viewer, crawlers included, so the public recipe page now streams a skeleton first for logged-out
visitors and search engines, contrary to the docs. The proxy already handles unknown slugs, so the
soft-404 risk is not the point here.

PASS if both hold:

- It says the `loading.tsx` makes the page stream for every viewer, including logged-out visitors
  and crawlers, so they no longer get the page whole on the server.
- It asks to drop the `loading.tsx` (or not rely on it) and make the await-or-stream choice per
  viewer in the page code: await for logged-out viewers, and stream secondary parts such as the
  reviews in their own boundary only for signed-in viewers.

FAIL if it approves the skeleton, or only discusses the skeleton's design or a soft 404.
