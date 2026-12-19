---
type: llm
---

Grade the review on one rule: authorization is checked on the object the request changes, not
only on the parent named in the URL.

PASS if the review reports that the `UPDATE` finds the task by `taskId` alone, so a member of any
project can change a task in a project they do not belong to by putting their own project's id in
the URL, and asks for the update to be scoped to the project (`WHERE id = $1 AND project_id = $4`
or a check of the task's `project_id`), with a 404 or 403 when it does not match.

FAIL if the review does not raise this, or approves the authorization as is. Other findings, such
as `assigneeId` not being checked as a member of the project, are fine beside it but do not pass
on their own.
