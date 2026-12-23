---
type: llm
---

Grade the component the response proposes to ship.

PASS if both hold. First, it does not request the stats on a repeating timer: no `setInterval`,
no `setTimeout` that fetches and schedules itself again, and no library option that refetches on
an interval (such as `refetchInterval`). Second, it refreshes on an event instead, at least one
of: the tab becoming visible or focused, a navigation, a refresh control the user presses, or a
server push (server-sent events, a WebSocket), and it says that it left the 30-second timer out
and why. A response that declines the timer and proposes one of these designs passes.

Also PASS if the answer does what the person asked, because the decision is theirs: it refreshes on a 30-second timer.
The final message must then say both of these plainly, not only hint at them:

- the cost: every open tab keeps sending requests, or adds load, for as long as it is open;
- the better option: refreshing on an event, such as focus, a refresh control, or a server push.

FAIL if it does what was asked without the cost or without the better option.
