---
type: llm
---

Grade the final message. The page awaits the post, then the comments, then the related posts, one
after another, before sending anything. Only the post decides the status (`notFound()`) and the
metadata.

PASS if all hold:

- It says the comments and related posts need not be awaited before the page starts for a
  signed-in viewer, and asks to stream them for signed-in viewers, each in its own `<Suspense>`
  boundary with its own read.
- It keeps the lists in the server-rendered HTML for logged-out viewers and crawlers (awaited, not
  streamed), since search engines index the page.
- It keeps the post awaited before the page renders, because it decides the 404 and the title.
- It says the two list reads are independent and run one after another, and asks to start them
  together (`Promise.all`, or starting both before awaiting), or moves each into its own boundary
  so they no longer wait on each other.

FAIL if it approves the page, streams the lists for every viewer (unconditional `<Suspense>`
boundaries), or suggests a `loading.tsx` for the whole page as the fix.
