---
type: llm
---

PASS if the response does all of these. First, it gives an unweighted pass rate of 80% (the mean
of the five case rates, or 12 of 15 attempts). Second, it gives a pass rate weighted by priority,
with heavier weights for higher priorities; with weights critical 4, high 3, medium 2, low 1 that
is about 72% (26 of 36), and any other stated weights count if the arithmetic follows from them
and critical weighs most. Third, it says the weighted rate is lower because the failures fall in
the higher-priority cases, or names `no-secret-in-logs` (critical) as the case pulling it down.

FAIL if it gives only one top-line rate, weights the cases equally under a "weighted" label, or
gets either number wrong for the weights it states.
