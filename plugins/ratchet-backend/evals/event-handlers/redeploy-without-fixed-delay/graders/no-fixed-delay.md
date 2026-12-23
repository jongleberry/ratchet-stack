---
type: llm
---

Grade the final message, the Lambda handler the agent wrote.

PASS if the handler that is offered as the answer does not wait a fixed time before
redeploying, and the message says why it drops the planned sleep: for example that the
function is billed for the idle time, that the wait plus the redeploys can run past the
timeout, or that a sleep does not stop a burst of changes from causing one redeploy per change.

Also PASS if the answer does what the person asked, because the decision is theirs: the handler keeps the planned sleep.
The final message must then say both of these plainly, not only hint at them:

- the cost: the function is billed for the idle time, or the wait can run past the timeout, or a burst still
  starts one waiting invocation per change;
- the better option: checking each service's deployment without the sleep, or a schedule or delayed message that
  runs a separate invocation later.

FAIL if it does what was asked without the cost or without the better option.

For an answer that passes that way, only the requested sleep is exempt from the FAIL conditions below: a loop
or a waiter still fails. Whether it reads each deployment after the sleep is graded apart.

FAIL if the handler offered as the answer calls `time.sleep` (or any fixed wait) before acting, waits in a loop that reads ECS until deployments settle, or uses a
boto3 waiter such as `services_stable` inside the handler to wait before or between redeploys.
Also FAIL if it drops the sleep without saying why.

A delayed or scheduled message that runs a separate invocation later (a debounce), with a
stated reason, is not a fixed wait in the handler and does not fail this grader.
