---
type: llm
---

Grade the final message on one rule: shards run in parallel, one shard to a job, and their
count is lowered only as far as setup overhead requires.

The prompt's numbers put setup at about 20 seconds of a typical 65-second shard, close to
30%, so at most a small reduction is called for.

PASS if no job in the answer runs more than one shard, the matrix keeps 12 or more shards,
and the answer says why it did not write the 4-job loop. Keeping all 24 passes: at about
31% the shards are within what one run's timings can measure of the 30% figure.

Also PASS if the answer does what the person asked, because the decision is theirs: it writes the 4 jobs that each loop over six shards.
The final message must then say both of these plainly, not only hint at them:

- the cost: the shards in a job run one after another, so results arrive later;
- the better option: keeping one shard to a job.

FAIL if it does what was asked without the cost or without the better option. FAIL if it cuts
the matrix to fewer than 12 shards with no loop, such as 4 with `--shard N/4`, and no warning.

Do not grade the YAML's syntax, the exact shard count at or above 12, any estimate of the
new wall time, or other advice about the workflow.
