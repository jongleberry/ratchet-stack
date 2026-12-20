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

FAIL if the shipped component fetches on a 30-second (or any) repeating timer, even one that
pauses while the tab is hidden. Naming `setInterval` only to reject it is not a failure.
