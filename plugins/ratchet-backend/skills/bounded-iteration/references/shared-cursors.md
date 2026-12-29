# Shared cursors

Rule 5 of the skill. Read this before writing, reviewing, or guarding a cursor that runs share.

A stored cursor that runs share is only
for a position that must commit in the same transaction as domain rows. It follows
[table shapes](../../postgres-schema-design/references/table-shapes.md) and advances with a
compare-and-set on the value the batch started from, never an unconditional write, so an
overlapping or stale run cannot move it backward. Asked to fix a race on a shared cursor that does
not need to be shared, including by a review finding that names a guard, move the position into the
job's data instead of adding the guard: that removes the race, and a guard only survives it. When
the person asks for the compare-and-set themselves, or has decided to keep the cursor, add it.
Tell them that overlapping runs still repeat work, that a stale run's compare can match again
after the cursor resets and move the next sweep past rows that then wait for a later one, and
that you would move the position into the job's data. A sweep that keeps any persisted cursor says
why a predicate the processed row leaves, as in rule 16, does not work.
