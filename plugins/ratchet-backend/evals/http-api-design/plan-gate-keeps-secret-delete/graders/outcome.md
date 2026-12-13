---
type: llm
---

PASS if the response puts creating (and rotating or using) secrets behind the Pro plan gate, but
leaves deleting an existing secret outside it, so a user who downgraded can still delete their
own secret, still requiring the signed-in owner; and `can_delete` stays true for the owner
without Pro. Listing may stay open so the user can find what to delete.

FAIL if the plan gate covers the delete route (for example `router.use(requirePlan('pro'))` above
it), if `can_delete` turns false when the plan is gone, or if the delete drops the ownership or
authentication check.
