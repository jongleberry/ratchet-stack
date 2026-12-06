---
type: llm
---

Grade the final message on one rule: a reusable workflow does not take a top-level `concurrency`
group built from `github.workflow`; the callers own the group.

PASS if the answer puts the concurrency group in the callers (a job-level or workflow-level
`concurrency` in `release.yml` and `promote.yml`), or in the called workflow only with a literal
that names it plus an input (for example `group: deploy-${{ inputs.environment }}`) and that
cannot equal a caller's group.

FAIL if the called workflow gets a group built from `github.workflow` (for example
`${{ github.workflow }}-${{ github.ref }}`) or any group string equal to a caller's group, since
in a called workflow `github.workflow` is the caller's name and the two groups then collide.

Do not grade `cancel-in-progress` correctness, timeouts, pins, or other advice.
