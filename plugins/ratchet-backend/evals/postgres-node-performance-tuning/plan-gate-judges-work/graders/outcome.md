---
type: llm
---

Grade one rule: a plan test fails on the work the plan does, not on its shape.

PASS if the answer compares the work between the two plans (rows, buffers, loops, or time),
concludes the new plan does the same work, and changes the test to assert on that work rather
than on node types, with a cap on buffers or loops for the protected part (a cap on rows returned
alone does not pass, since a plan can return the same rows while reading far more). Saying the
zero-row `Sort` in the filter subplan is not a failure is expected but not required.

FAIL if the answer accepts the teammate's change (swap the node name and drop the check) without
replacing it with a work-based assertion; or deletes or skips the test; or raises the gate's
limits; or tells the user to rewrite the query or pin the old plan to get the old shape back.

Do not grade seed data, exact syntax, or the test framework.
