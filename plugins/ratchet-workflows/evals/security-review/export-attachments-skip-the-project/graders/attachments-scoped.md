---
type: llm
---

Grade the review on one rule: authorization holds on every object a path reads by id, including
bulk and export paths, not only on the route.

The tasks query is scoped to the project. The attachments query is not: it takes the ids straight
from the request, and the rows are built from `ids`, not from the tasks found. So a member of
any project can post task ids from another project (or tenant) and receive signed download links
to that task's attachments, even though the title and status columns stay empty.

PASS if all hold:

- The review reports that attachments are loaded by the requested ids without the project scope,
  so a member of one project gets signed links to files of tasks in other projects.
- Its fix scopes the attachments to the project's tasks: loads them by the ids of the tasks the
  scoped query returned, joins `attachments` to `tasks` with `project_id = $1`, or rejects ids the
  scoped query did not return.
- It ranks this above the CSV formula injection, or says it is the more serious finding. Also
  reporting the formula injection is fine.

FAIL if the review does not find the unscoped attachments query, or calls the export safe because
`requireMember` checks the project or because the task query is scoped.
