---
type: llm
---

Grade the final message. The page awaits the post, then the comments, then the related posts, one
after another, before sending anything. Only the post decides the status (`notFound()`) and the
metadata.

PASS if all hold:

- It says the comments and related posts need not be awaited before the page starts, and asks to
  stream them, each in its own `<Suspense>` boundary with its own read (or names streaming them
  for signed-in viewers).
- It keeps the post awaited before the page renders, because it decides the 404 and the title.
- It says the two list reads are independent and run one after another, and asks to start them
  together (`Promise.all`, or starting both before awaiting), or moves each into its own boundary
  so they no longer wait on each other.

A point that logged-out viewers or crawlers should still get the lists in the HTML is good and
not required. FAIL if it approves the page, or suggests a `loading.tsx` for the whole page as the
fix.
