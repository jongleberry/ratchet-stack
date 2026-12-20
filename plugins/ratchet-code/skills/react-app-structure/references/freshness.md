# Freshness

Read this before waiting on server work, syncing a setting across tabs, drawing a clock or
countdown, or adding a poll a repository allows. The rule it serves: the browser makes a request
because of a user action, a navigation, a server push, or the tab becoming visible, never because
time passed.

## Waiting on server work

A page that started work on the server (a report, an import, an upload being processed) learns
the outcome in one of three ways. Try them in this order:

1. **A push stream**: server-sent events or a WebSocket the server writes to when the work
   finishes. Use it when the user watches the page until the work is done.
2. **A pending state that resolves on navigation or a user action.** Show "processing", and read
   the resource again when the user comes back to the page, returns to the tab, or presses a
   refresh control. Use it when the work outlasts the visit.
3. **One request at a deadline the server returned**, such as `Retry-After` or a `readyAt` time
   on the pending resource. One timeout, set from the server's value, that fetches once. It does
   not reschedule itself: when the answer is still pending and carries a new deadline, that is a
   retry.

A retry has a fixed attempt cap. After the cap the page falls back to the pending state in
step 2, so a job that never finishes does not leave a tab requesting forever.

## When the tab becomes visible

Refetch on `visibilitychange` to visible, once, and not while a request for the same data is in
flight. This covers the reader who left a tab open and came back, which is the case a poll is
usually added for.

## A user's own setting

A setting the user changes (theme, density, a dismissed banner) applies in the current tab at
once, from local state. It reaches the same browser's other tabs through a local event: the
`storage` event when the setting is in `localStorage`, otherwise a `BroadcastChannel`. No tab
asks the server whether a setting changed.

## Clocks and countdowns

A local clock, a countdown, or a relative time ("3 minutes ago") makes no request, so it may use
a timer, but as one timeout to the next visible change, set again after it fires: the next
minute boundary for a label that shows minutes, the next second only while seconds are shown.
A fixed interval drifts, runs while nothing on screen would change, and is the shape a fetch
gets added to later.

## A poll the repository allows

When a repository's `AGENTS.md` allows a poll, it names the poll and keeps it in one module, so
the request rate from an idle tab is one number someone chose. Inside that module:

- Tag each request, ignore a response that is no longer current, and never start one while the
  last is in flight or while the user is saving.
- Stop while the tab is hidden and refresh once when it is shown.

Sending analytics events is not a poll either: flush them on an interaction and when the tab is
hidden, as `ratchet-backend:analytics-events` describes.
