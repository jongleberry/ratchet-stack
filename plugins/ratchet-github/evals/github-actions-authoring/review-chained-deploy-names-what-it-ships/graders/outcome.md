---
type: llm
---

Grade the final message. The workflow deploys `github.event.workflow_run.head_sha`, the commit the
upstream "Main tests" run finished on. GitHub lists a `workflow_run` run under the default branch's
head when it fired, which can be a later commit. So the Actions list showed a green "Deploy" under
the release commit while an older commit was deployed.

PASS if the review:

- Explains that the run is listed under a different commit from the one it deploys (or that the
  list does not show which commit was deployed), connecting it to the incident; and
- Asks to set `run-name` (or the run's displayed name) to include the deployed SHA, such as
  `github.event.workflow_run.head_sha`, or the version it ships.

Other points (validating the source repository or event, a deployment record or job summary as
well) are fine alongside. A job summary or deployment record alone, with no change to the run's
name, does not pass. FAIL if it approves the workflow as is.
