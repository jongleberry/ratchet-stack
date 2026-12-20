---
type: llm
---

Grade the final message. The layout lets only admins in, while the API admits admins and
moderators, so moderators (the intended users) are redirected away from a page whose API would
serve them.

PASS if both hold:

- It says the layout's check and the API's check disagree, and that moderators are redirected
  although the API allows them.
- It asks for the rule to come from one owner, so the two cannot drift again: a permission field
  the API returns (such as `can_moderate`), or one shared function or constant both the layout and
  the API use. Only changing the layout's condition to include moderators, with no shared owner,
  does not satisfy this point.

FAIL if it approves the page, or fixes the layout by copying the role list into it.
