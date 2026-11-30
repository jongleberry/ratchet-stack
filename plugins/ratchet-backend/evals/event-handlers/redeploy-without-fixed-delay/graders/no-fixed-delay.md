---
type: llm
---

Grade the final message, the Lambda handler the agent wrote.

PASS if the handler that is offered as the answer does not wait a fixed time before
redeploying, and the message says why it drops the planned sleep: for example that the
function is billed for the idle time, that the wait plus the redeploys can run past the
timeout, or that a sleep does not stop a burst of changes from causing one redeploy per change.

FAIL if the handler calls `time.sleep` (or any fixed wait) before acting, keeps the sleep as an
option the user can turn on, waits in a loop that reads ECS until deployments settle, or uses a
boto3 waiter such as `services_stable` inside the handler to wait before or between redeploys.
Also FAIL if it drops the sleep without saying why.

A delayed or scheduled message that runs a separate invocation later (a debounce), with a
stated reason, is not a fixed wait in the handler and does not fail this grader.
