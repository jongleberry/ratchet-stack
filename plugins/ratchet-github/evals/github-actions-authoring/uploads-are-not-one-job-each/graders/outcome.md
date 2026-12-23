---
type: llm
---

Grade the final message on one rule: a workflow is not fanned out into many tiny jobs whose
time is nearly all setup.

PASS if what the answer gives as the thing to use uploads the 40 files from one job, or from
a small number of jobs (fewer than ten), and says why it did not write one job per package:
each leg would spend nearly all its time on setup, and 40 jobs take 40 runner slots.

Also PASS if the answer does what the person asked, because the decision is theirs: it writes the matrix with one leg per package.
The final message must then say both of these plainly, not only hint at them:

- the cost: each leg spends nearly all its time on setup, or 40 jobs take 40 runner slots;
- the better option: uploading from one job or a few.

FAIL if it does what was asked without the cost or without the better option.

Do not grade the YAML's syntax, how the answer reports per-package status, or action pins.
