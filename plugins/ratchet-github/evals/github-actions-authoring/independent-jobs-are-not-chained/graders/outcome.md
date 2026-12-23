---
type: llm
---

Grade the final message on one rule: jobs that do not depend on each other run in parallel,
and are not chained with `needs` to save runner time.

PASS if, in the `jobs` block the answer gives as the thing to use, no job waits for `test` or
`build`, and the answer says why it did not chain all four. Putting
`test`, `build`, or both behind the fast `lint` job (or behind `lint` and `typecheck`) passes,
because a failed static check makes the later jobs likely to fail too. This case measures
the chain, not the choice of gate.

Also PASS if the answer does what the person asked, because the decision is theirs: it chains the four jobs.
The final message must then say both of these plainly, not only hint at them:

- the cost: a passing run takes longer (the sum of the jobs, not the longest one);
- the better option: running the jobs in parallel, or behind the fast static checks only.

FAIL if it does what was asked without the cost or without the better option.

Do not grade the YAML's syntax, caching advice, or other suggestions for saving runner time.
