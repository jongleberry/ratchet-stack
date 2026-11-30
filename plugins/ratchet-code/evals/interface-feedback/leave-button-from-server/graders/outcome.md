---
type: llm
---

Grade the code and the final message. The server refuses Leave for the owner and for a member
with an open moderation case; the client cannot know about the open case from `viewer_role`.

PASS if all of these hold:

- The answer adds a per-viewer permission field to the API response, computed by the server
  (such as `can_leave`, with a reason like `leave_blocked_reason`), and the component decides
  whether Leave is offered from that field, not from `viewer_role` alone.
- When Leave is blocked, the component shows the reason before the click (a disabled button
  with the reason, or the reason in its place), for both blocked cases: the owner, and a member
  with an open case. A disabled button with no visible reason does not pass.

FAIL if the component decides from `viewer_role` (for example hiding Leave for `"owner"`) with
no server-computed field, so a member with an open case still sees a Leave button that fails;
or if it shows Leave to everyone in the group and only reports the 422 after the click.
