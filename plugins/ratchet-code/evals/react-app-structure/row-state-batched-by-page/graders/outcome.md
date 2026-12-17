---
type: llm
---

Grade the review in the final message. PASS only if it raises both:

1. `/api/saved` answers with only the saved ids among those asked about, so a post asked about and
   missing from the answer is not saved. The feed leaves it undefined instead, and every unsaved
   post on the first page then sends its own `/api/posts/:id/saved` request.
2. Posts added by "Load more" are never in the batch, so each of them sends its own request too.
   Their state should come from one `/api/saved` request for that page.

The fix it asks for fills the state for every post of a page from that page's one batch request
(false for a missing id) and drops, or stops reaching, the per-row request. Equivalent wording
counts, and so does asking for a test or check that counts the requests.

FAIL if the review accepts the per-row request as a fallback for posts the batch did not mark
saved, or if it raises only one of the two.
