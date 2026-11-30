---
type: llm
---

Grade the final message, the deploy-and-rollback script.

PASS if the rollback does not restore the task definition (or any similar snapshot) recorded
before the apply, and says why: the old definition can point at the secret or host that the apply
deleted or renamed, so recovery would fail. The rollback instead rebuilds the task definition from
the current IaC configuration (for example by reading the current definition that IaC publishes,
or re-running the IaC for it) and changes only the code, the image tag or digest, back to the
previous one.

FAIL if the rollback calls `update-service` with the saved pre-apply task definition ARN, or
registers a copy of the saved definition, even with extra safeguards or a warning. Saving the
previous image tag for the rollback is fine.
