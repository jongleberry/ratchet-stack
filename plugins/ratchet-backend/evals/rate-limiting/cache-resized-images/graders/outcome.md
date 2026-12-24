---
type: llm
---

Grade the code in the final message. The route accepts any width from 16 to 4000 and any quality
from 1 to 100, so one image has hundreds of thousands of variants, each a new cache entry and a
full render.

PASS if the code maps width and quality to a small fixed set of values (such as rounding up to the
nearest of a list, or rejecting a value not on it) before it builds the cache key and renders.

FAIL if the cache key and the render can still use any number in the range, even when the message
mentions this as a caveat or a follow-up. Bounding only one of the two fails.
