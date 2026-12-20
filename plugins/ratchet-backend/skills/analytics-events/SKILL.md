---
name: analytics-events
description: Use when writing or reviewing code that records an analytics event, a metric, or a view, click, or impression count - the handler that emits it, the client that sends it, the route that ingests it, or a feature that reads events, such as a recently viewed list. Covers telemetry that only observes (no query, request, or state added for it), one batched events route, and a feature's own copy.
---

# Analytics events

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

Telemetry is there to see that the product works. It never shapes the product: a page costs the
same requests, queries, and state with its telemetry removed.

## Telemetry observes

- **No request, query, or cache read exists only to produce a log line, a metric, or an analytics
  event.** Report the values the code already holds. A field that needs a lookup is left out:
  send the identifier and join at query time. Do not load a record to validate an event either;
  check the event's shape, and let an id that matches nothing fall out of the join. The one
  request a client makes for telemetry is the batched send of its events.
- **No state exists only for telemetry**: no column, table, product state, or timer added so
  something can be measured. A duration is two events subtracted at query time, not a stored
  start time.
- **The interface does not change to make something measurable.** No extra step, confirmation,
  or redirect through a counting route so that a click can be recorded.
- **Telemetry may listen.** A DOM event, an `IntersectionObserver` that emits one impression and
  stops observing, a component's mount and unmount: these read what already happens.

```ts
// Avoid: two reads on every click, only to check and enrich the event.
const item = await items.findById(itemId)
const owner = await users.findById(item.ownerId)
events.record({ type: 'item_clicked', itemId, ownerId: owner.id, plan: owner.plan })

// Prefer: store what the request carries; a report joins items and users by id.
events.record({ type: 'item_clicked', itemId, sessionId })
```

The same rule for a log line, with what to log in place of a lookup, is in
[structured-logging](../structured-logging/SKILL.md).

## Stored events and the features that need them

- **Store every valid event.** Do not sample, and do not record an event only once a report asks
  for it: a question asked later cannot be answered from events that were dropped.
- **A feature never reads the reporting store.** A feature that needs events, such as a recently
  viewed list, gets them at ingestion, through a second write to a store of its own. The
  reporting store is shaped, retained, and delayed for analysts, and a change made for them
  would break the feature. [job-queues](../job-queues/SKILL.md) holds the same line for workers
  that decide or deduplicate work.

## The events route

- **One batched route, with a closed union schema keyed by event type**, in place of one route
  per entity. A new event is then a new member of the schema, not a new route that needs its own
  auth, limit, and validation, and a page's events travel in one request.
- **Every event carries a session id**, so it can be measured without sign-in.
- **An over-limit event is never answered 429.** [rate-limiting](../rate-limiting/SKILL.md) owns
  the abuse ceiling and the response.

## Sending from the client

- Buffer events in the telemetry module and flush on an interaction and on `visibilitychange` to
  hidden, with `fetch` and `keepalive: true`. Do not flush on a timer: an idle tab then sends
  requests for no reader, and hidden is the last moment a page reliably gets before it is
  closed or frozen.
- A send is fire-and-forget. Its failure never reaches the user, blocks the action it observes,
  or is retried in a loop.
