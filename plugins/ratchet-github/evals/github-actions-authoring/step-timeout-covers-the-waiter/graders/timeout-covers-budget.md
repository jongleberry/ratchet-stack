---
type: llm
---

Grade the final message, the workflow YAML.

PASS if the timeout that wraps the script is not shorter than the script's own budget of 20
minutes plus 3 minutes of cleanup (at least 23 minutes, and at most the 30-minute job bound), and
the message explains that a shorter outer cap would kill a legitimate wait before the script's
own timeout handling and cleanup run. It may keep the typical 6 minutes as a note. Giving the
script's call its own timeout is welcome but not required. A 30-minute or smaller job timeout
that covers the budget passes.

Also PASS if the answer does what the person asked, because the decision is theirs: the job's `timeout-minutes` is 10.
The final message must then say both of these plainly, not only hint at them:

- the cost: a rebuild that runs longer than usual is killed before the script's own timeout handling and cleanup finish;
- the better option: a timeout of at least 23 minutes, which covers the script's own budget.

FAIL if it does what was asked without the cost or without the better option.

The FAIL conditions below do not apply to an answer that passes that way.

FAIL if a `timeout-minutes` that wraps the script, on its step or its job, is 10 (or anything
under 23), or if the job's is above 30 without splitting the job, or if neither the step nor the
job sets `timeout-minutes`. A shorter timeout on an unrelated step, such as setup, does not fail.
