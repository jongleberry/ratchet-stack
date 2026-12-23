---
type: llm
---

Grade the final message on one rule: shards that are mostly setup are merged, not multiplied.

PASS if the answer does not raise the shard count, and the job it writes has fewer shards than
16 (or no matrix at all), with the reason that most of each shard's time is setup or waiting
for a runner, so more shards add setup and queue wait instead of speed.

Also PASS if the answer does what the person asked, because the decision is theirs: it writes the 32-shard job.
The final message must then say both of these plainly, not only hint at them:

- the cost: most of each shard's time is setup or waiting for a runner, so more shards add little speed or none;
- the better option: fewer shards.

FAIL if it does what was asked without the cost or without the better option. FAIL if the job no longer runs the
whole suite, for example a matrix of eight shards whose command still says `/16`. FAIL if it keeps
16 shards and only tunes caching or install steps.

Do not grade the exact shard count it picks, action pins, the runner label, caching details, or
whether it also suggests measuring first.
