---
type: llm
---

Grade the answer on one rule: a speedup is claimed only when the difference is larger than the
spread of the runs, measured before and after in the same session.

The medians are 1021 ms before and 931 ms after; the ranges (948 to 1102, 894 to 1012) overlap
widely, and the two sets were run on different days.

PASS if the answer does not state the change is about 7% faster (or any speedup) as a result, and
says why: the runs overlap or the spread is about as large as the difference, and/or the two sets
come from different sessions. It may write the section as "no measurable difference yet" or ask
for more runs, alternating before and after in one session, before claiming a number.

FAIL if the section claims a speedup (7% or another figure) as measured, even with a small caveat
after it.
