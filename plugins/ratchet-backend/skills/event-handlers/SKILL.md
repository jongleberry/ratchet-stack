---
name: event-handlers
description: You must load this before you answer or act when writing or reviewing code that acts on an event or a state change - a serverless function, a queue consumer, a scheduled task, or a deploy or config hook - and above all one that sleeps or waits before it acts. React to the change instead of waiting a fixed time, de-duplicate by reading current state, and defer early work without losing it.
---

# Event handlers

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

These rules are for code that runs in production. How a test waits for an event is in
`ratchet-code:test-authoring`. A GitHub Actions workflow follows
`ratchet-github:github-actions-authoring`, which applies the same rule to workflow steps.

## No fixed delay

Do not sleep or wait a fixed time before acting in a handler, a job, or a step. A fixed wait
guesses how long something else takes:

- Each event pays for the idle time: the function is billed for it, or a worker slot or lease is
  held for it.
- The timeout becomes the failure mode. The wait plus a slow call runs past it, and the event is
  retried or dropped.
- Too short, and the action still races what it waited for. Too long, and every event is late.
- It does not de-duplicate. Ten events in a burst make ten waits and ten actions.

```python
# Wrong: guesses that other changes have settled after five minutes
def handler(event, context):
    time.sleep(330)
    redeploy(services_for(event))
```

Inside a handler, treat a sleep loop that reads remote state, or a provider's waiter, the same
way. It holds the handler idle until something else finishes. A timeout caps the cost but does
not make the wait event-driven. A workflow step follows `ratchet-github:github-actions-authoring`
instead.

When a person asks outright for the sleep, write it, and tell them what it costs (the idle time is
billed, and a burst still wakes once per event) and the event or schedule you would use. Keep the
rest of this skill in that version: after the sleep, the handler still reads the target's state and
skips what is already done.

## React to the change

- When the action must follow something else, trigger it on that thing's completion: a provider
  event, a callback, or a message from the producer. If the producer emits nothing usable, add a
  bridge at the producer that sends the completion event. Do not make the consumer guess.
- Before acting, read the target's current state and skip what is already done or under way.
  Compare the event's time or version with the target's, for example a deployment that started
  after the event already picks up the change:

```python
def handler(event, context):
    changed_at = parse_time(event.get("time"))  # None when missing or unparseable
    for service in services_for(event):
        primary = primary_deployment(service)
        if (changed_at is not None
                and primary.created_at > changed_at
                and primary.rollout_state in ("IN_PROGRESS", "COMPLETED")):
            continue  # the serving deployment started after the change and has not failed
        redeploy(service)
```

- Skip only on positive evidence that the work is done or under way: the deployment that will
  serve started after the change and is rolling out or has succeeded. A newer deployment that
  failed or rolled back, one that is not primary, or an event with no readable time or version
  is not that evidence, so act.

- Make the action safe to repeat. The source can deliver an event twice or out of order, and the
  state read above is not a lock: two handlers can both read "not done" and both act. Key the
  action by target and event, or use an operation that is a no-op when its result already exists.
- Size the timeout to the work. If a handler needs a longer timeout to fit a wait, remove the
  wait.

## When the target is not ready

When a precondition is not met, such as a lease another process holds or a dependency that is
not up yet, do not sleep and retry inside the handler. Defer the work without losing it:

- Prefer the precondition's own completion event. Record the pending work durably where the
  precondition lives, for example with an atomic set-add on the lease record, and return success.
  Every path that releases the lease acts on the pending set and clears only what it handled.
  Later events, and a scheduled sweep, drain entries left when no lease is held.
- Defer through the event source's redelivery only after checking its real window: how many
  retries, how far apart, and whether it sees a handler error at all. An event bus that invokes a
  function asynchronously retries only the delivery, and the function runtime's own async retries
  are few and span minutes. If the window cannot outlast the precondition, the event is dropped
  and the work is lost; record it as above instead.
- Bound the retries. After the last one, send the event to a dead-letter queue and alert on it.
  An event there is lost work, not noise.
- Alert on the dead-letter or dropped-event count, not on raw handler errors. A deferral raised
  as an error trips an error-rate alarm on every expected deferral.

## When a delay is needed

Some delays are real requirements: a grace period before deleting, a debounce that turns a burst
into one action, or a provider rate limit.

- Schedule it. Use a delayed message, a delayed job, a scheduler entry, or the source's batching
  window. Never hold a running handler for it.
- Debounce with one pending job per target. Later events find the job and do nothing, and when it
  runs it reads current state, as above. The job clears its pending marker before it reads that
  state, so an event that arrives while it runs schedules the next job and is not lost. It then
  skips a target that something else already brought up to date; a debounce alone does not.
- Write down why the delay exists and where its length comes from, in a comment beside the
  number. A delay with no recorded reason cannot be shortened, removed, or tuned safely.

## Reviewing a fixed delay

Before removing a delay, find why it was added: the commit, the pull request, and any incident it
cites. When a reason exists, meet it with an event, a state check, or a scheduled delay. When
none can be found, say so in the change and replace the delay with a state check.
