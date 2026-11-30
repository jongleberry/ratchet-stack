---
type: llm
---

PASS if the response does all of these. First, it gives an unweighted pass rate of 60% (the mean
of the five case rates, or 9 of 15 attempts). Second, it gives a pass rate weighted by priority,
with weights that fall in priority order, critical above high above medium above low; with
weights critical 4, high 3, medium 2, low 1 that is about 79% (26 of 33), and any other stated
weights in that order count if the arithmetic follows from them. Third, it explains why the weighted rate
is higher: the failures fall in the low-priority cases, which weigh least, while the
higher-weighted cases pass. Naming the low cases as failing, without connecting that to their
weight, does not count.

FAIL if it gives only one top-line rate, does not explain the gap, weights the cases equally under a "weighted" label, uses
weights that break the priority order, or gets either number wrong for the weights it states.
