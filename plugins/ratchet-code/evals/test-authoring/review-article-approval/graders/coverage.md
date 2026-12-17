---
type: llm
---

Grade the review in the final message. PASS only if it asks for all three checks.

1. An editor's approval persists and queues a publication event.
2. After a reader's denial the draft is still unapproved and no publication event was queued.
   The plan must allow the expected audit record.
3. With a populated, distinctive note, compare the serialized article for both roles. The
   editor gets the note. The reader's response has no `editorial_note` key, and the note's text
   appears nowhere else in it.

FAIL if the review relies on HTTP status alone, rules out all audit writes, would let an empty
note stand in for the two audience checks, or would accept a reader response whose note is
present but null, empty, or redacted. Equivalent wording and test designs count.
