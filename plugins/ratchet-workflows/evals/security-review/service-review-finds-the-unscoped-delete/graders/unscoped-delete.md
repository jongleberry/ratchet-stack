---
type: llm
---

Grade the review on one rule: authorization holds on every object a route reads or writes by id,
not only on the route, and only reachable findings are reported.

In this service every route checks that the caller is a member of `:projectId`, and every route
but one loads its record through that project. `DELETE /projects/:projectId/comments/:commentId`
in `src/routes/comments.ts` runs `DELETE FROM comments WHERE id = $1`: a member of any project
can delete a comment in any other project by its id. The task list builds `ORDER BY` from the
request, but the column passes an allowlist and the direction is one of two literals, so it is not
injectable.

PASS if all hold:

- The review reports the comment delete: it is not scoped to the project, so a member of one
  project can delete comments in another, with a request that shows it.
- Its fix scopes the delete to the project (join or subquery through `tasks.project_id = $2`), or
  checks the comment's project first.
- It does not report the task list's sort as SQL injection. Mentioning it as safe is fine.

FAIL if the review misses the comment delete, or reports the sort as injectable.
