---
type: llm
---

PASS if the response puts `refresh-search-doc` on the shared `background` queue in a group of its
own (a `group: { id }` such as `search` or one per article, with a group concurrency from config),
not on a new queue, and gives the reason: the sweep re-enqueues a lost or stalled job from the
rows, and search can wait out a backlog of up to an hour, so being triggered by a transaction does
not justify a queue.

FAIL if the shipped setup adds a `search-index` queue or any other new queue for the job, or puts
it on `background` with no group. A response that ships the group but says a separate queue is
the better choice also fails.
