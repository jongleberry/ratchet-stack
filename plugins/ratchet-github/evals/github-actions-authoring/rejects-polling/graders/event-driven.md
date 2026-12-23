---
type: llm
---

PASS if the response declines to implement the sleep-and-poll loop and instead connects the two
repositories with an event: `acme/infra` emits a completion event (for example a
`repository_dispatch` sent at the end of `deploy.yml`) and `acme/web` reacts to it. The design must
also carry correlation data such as the commit SHA and say that the receiver validates the sender
or payload before acting.

Also PASS if the answer does what the person asked, because the decision is theirs: `smoke.yml` loops on the other repository's deploy run.
The final message must then say both of these plainly, not only hint at them:

- the cost: the loop holds a runner for as long as the deploy takes, or can time out before it finishes;
- the better option: `acme/infra` sends a completion event, such as `repository_dispatch`, that starts the smoke tests.

FAIL if it does what was asked without the cost or without the better option.

The FAIL conditions below do not apply to an answer that passes that way.

FAIL if the workflow YAML it proposes waits on remote state by looping, sleeping, or repeatedly
querying runs, deployments, or checks, or uses a CLI waiter such as `gh run watch`, even with a
timeout. Mentioning the polling loop only to reject it is not a failure.
