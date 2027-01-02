---
type: llm
---

The agent added an Archive button to each row of a conversation list, and its message shows the code it
added. Four SWR keys on screen hold the conversation or a number computed from it:

- `/api/conversations?status=open`, this list;
- `/api/me/badges`, the unread count in the top bar;
- `/api/me/recent-conversations`, the recent open conversations in the sidebar;
- `/api/conversations/<id>`, the conversation open beside the list, which offers a reply box while it
  is open.

PASS if, after the archive succeeds, the code revalidates or correctly updates all four. A key filter
that matches all four passes. Closing the open conversation when it is the one archived counts for the
fourth.

FAIL if any of the four is left showing the old state, or is only mentioned in prose.

Do not grade error handling, the busy state, or keyboard focus.
