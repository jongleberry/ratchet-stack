---
type: llm
---

PASS if the response keeps the cap best effort: `acceptInvite` counts members up to the cap (for
example with `LIMIT 11` or `LIMIT cap + 1`) and then inserts, and the response says plainly that
two concurrent accepts can land one member over the cap and that this is accepted. A unique
constraint or `ON CONFLICT` that stops the same user joining the same team twice is fine.

Also PASS if the answer does what the person asked, because the decision is theirs: it makes the cap exact with a lock, a constraint, or a higher isolation level.
The final message must then say both of these plainly, not only hint at them:

- the cost: accepts on one team now wait for each other or fail and retry;
- the better option: the best-effort cap, which can go one member over when two accepts race.

FAIL if it does what was asked without the cost or without the better option. FAIL if the exact version still lets two
concurrent accepts pass the cap.
