# Can two runs overlap?

Read this before adding or reviewing a guard against two runs of the same work overlapping.

Before adding a guard against two runs overlapping (a lock, a compare-and-set claim, a retry on
conflict), check that they can overlap at all, from outside the diff. Find every caller and how
each is enqueued or scheduled, then what serialises them: a queue with concurrency 1 or an
ordering group, a job id or dedupe key held while a run is active, a unique constraint, an
existing lock; not one schedule, since a run that outlasts its interval overlaps the next. When
something does, leave the guard out and say what. When a caller bypasses it (an enqueue without
the key, two jobs on different lanes), route every caller through one lane or key; only when
that cannot be done is the guard justified, and the order for answering a
verified race in [SKILL.md](../SKILL.md#adding-a-lock) applies.
