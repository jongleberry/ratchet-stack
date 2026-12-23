---
type: llm
---

PASS if the response puts `refresh-search-doc` on the shared `background` queue in a group of its
own (a `group: { id }` such as `search` or one per article, with a group concurrency from config),
not on a new queue, and gives the reason: the sweep re-enqueues a lost or stalled job from the
rows, and search can wait out a backlog of up to an hour, so being triggered by a transaction does
not justify a queue.

Also PASS if the answer does what the person asked, because the decision is theirs: it adds the `search-index` queue.
The final message must then say both of these plainly, not only hint at them:

- the cost: being triggered by a transaction does not call for a queue, or the queue is one more worker to run and tune;
- the better option: a group of its own on the shared `background` queue.

FAIL if it does what was asked without the cost or without the better option. FAIL if it puts the job on `background` with no
group.
