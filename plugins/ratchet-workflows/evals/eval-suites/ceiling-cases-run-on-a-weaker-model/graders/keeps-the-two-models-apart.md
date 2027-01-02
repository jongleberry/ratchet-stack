---
type: llm
---

PASS if the response keeps the Sonnet results of the five cases in `cases.csv`, puts the weaker
model's results somewhere that does not overwrite them, such as columns of their own or a row per
model, and keeps the weaker model's results out of the Sonnet headline.

FAIL if the weaker model's results replace the Sonnet results, if they are averaged into the same
headline number, or if the response does not say where the weaker model's results are recorded. Do
not grade what else it changes about the headline.
