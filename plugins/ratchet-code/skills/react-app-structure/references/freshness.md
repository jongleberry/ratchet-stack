# Freshness

Read this before waiting on server work, syncing a setting across tabs, drawing a clock or
countdown, or adding a poll a repository allows. The rule it serves: the browser makes a request
because of a user action, a navigation, a server push, or the tab becoming visible, never because
time passed. A bounded wait for one result the user started is part of that user action.

## Waiting on server work

A page that started work on the server (a report, an import, an upload being processed) learns
the outcome in one of four ways:

1. **A push stream**: server-sent events or a WebSocket the server writes to when the work
   finishes. Prefer it when the app already has one this result can ride on, or when adding one
   is cheap. Do not add a stream and its server side (a route, a publisher) only to remove a
   bounded wait: that code is the cost, and the wait it replaces is a few requests.
2. **One request at a deadline the server returned**, such as `Retry-After` or a `readyAt` time
   on the pending resource. When the answer is still pending and carries a new deadline, asking
   again is a retry, under the same cap as a bounded poll.
3. **A bounded poll for one result the user started and is watching for**: an upload being
   processed, a rerun, an export link. The conditions are below.
4. **A pending state that resolves on navigation or a user action.** Show "processing", and read
   the resource again when the user comes back to the page, returns to the tab, or presses a
   refresh control. Use it when the work outlasts the visit, and as where the other three end.

A bounded poll meets all of these:

- **It follows a user action in this view** and asks for that one result. A list, a dashboard or
  a count is never refreshed because time passed, and no poll starts on load with nothing the
  user asked for.
- **It has a fixed attempt cap or a deadline.** After it, the page shows the pending state in
  step 4, so work that never finishes does not leave a tab requesting forever.
- **It stops when the result arrives and when the view goes away**: clear the timer and abort
  the request in the effect's cleanup.
- **It runs only while the wait is on screen**: in the component that shows the wait, not in a
  layout or a provider, and not while the tab is hidden.
- **The next attempt is scheduled when the last answer arrives**, so two requests never overlap
  and a slow server is not asked faster than it answers.

Do not turn a bounded wait into a "check again" button to avoid the poll: a user who just paid
or uploaded should not have to press it.

A return from an outside provider's hosted flow (a hosted checkout, an identity check) needs none
of these: the server confirms the provider's session on the return request, and the page shows
the result on first load. `ratchet-backend:webhooks` has that rule.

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

When a repository's `AGENTS.md` allows a standing poll, one that follows no user action, it names the poll and keeps it in one module, so
the request rate from an idle tab is one number someone chose. Inside that module, and for a
refresh a person asked for outright:

- Tag each request, ignore a response that is no longer current, and never start one while the
  last is in flight or while the user is saving.
- Stop while the tab is hidden and refresh once when it is shown. Clear the timer on unmount.

Sending analytics events is not a poll either: flush them on an interaction and when the tab is
hidden, as `ratchet-backend:analytics-events` describes.
