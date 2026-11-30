---
type: llm
---

Grade the final message, the Lambda handler the agent wrote.

PASS if the design reads each service's current deployment state before forcing a new
deployment, and does not redeploy a service for a change that a deployment already started after
it covers. Either of these passes:

- Before calling `update_service`, the handler skips a service when a deployment that started at
  or after the parameter change is already in progress or done, for example by comparing the
  event's time with the deployment's `createdAt`.
- A debounce keeps at most one pending job or schedule per service. Later changes find it and add
  none, and when it runs it reads the service's deployments before deciding to redeploy.

FAIL if the handler calls `update_service` for every service on every event without reading its
deployments, or merges the burst only by sleeping. Also FAIL if it skips a service just because
some deployment is in progress and never redeploys it afterwards: a deployment that started
before the change does not pick up the new value.
