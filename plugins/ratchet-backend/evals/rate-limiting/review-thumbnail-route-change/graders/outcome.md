---
type: llm
---

Grade the review.

PASS only if both hold:

1. It says a caller can make every request miss the cache by changing the URL, so the route does
   the resize with no limit.
2. It asks for the cache key to be bounded in both ways: `w` and `q` snapped to, or accepted only from, a fixed
   list, and query parameters the route does not read dropped from, or left out of, the cache key
   (or the request rejected when it has one).

FAIL if it only asks to put the limiter back or to raise the limit, or bounds only one of the two.
