---
name: usage-aware-dispatch
description: You must load this before you answer or act when dispatching agent work across several subscription accounts or harnesses, choosing which account or model runs a task, or handling a worker that hit a usage limit. Covers accounts as config, a spending order and floors, quick tasks on a small model, reading remaining usage before dispatch, and waiting for a reset instead of failing.
---

# Usage-aware dispatch

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

A dispatcher that spreads work over several subscriptions decides, for each task, which account
pays for it. Subscriptions have no bill per call; what runs out is the usage window. The goal is
to keep work moving without draining an account that something else needs, and without failing a
task only because quota ran out for a few hours.

Who owns a task, and how to brief its worker, is in `agent-coordination`. This skill covers only
which account and model run it.

## Accounts are config

List each account as data, not as names in prose or code:

```yaml
accounts:
  - id: codex-a
    harness: codex
    machines: [build-1]
    floor: 15 # percent remaining at which it takes no new work
    order: 1 # place in the spending order for large work
  - id: claude-b
    harness: claude
    machines: [build-1, build-2]
    floor: 20
    order: 2
quick_model: { account: claude-b, model: haiku }
default_wait_minutes: 60
```

- An account carries its harness, the machines it can run on, its floor, and its place in the
  spending order. Changing an order or a floor is a config edit, not a code change.
- Keep real account names, plans, and machine names in the consuming repository's private config.

## Choose the account

1. **A quick task** (a lookup, a one-file edit, a summary, a mechanical rewrite) goes straight to
   the configured small, fast model. It does not walk the spending order: a large model's window
   is worth more than a quick task saves.
2. **Large work** walks the spending order and takes the first account that is eligible:
   - its harness can do the task, on a machine the task can use;
   - it is not held as a reserve (see below);
   - its remaining usage, read just now, is above its floor in every window.
3. Record the choice: the task, the account, the model, and the reading it was chosen on.

Read remaining usage before every dispatch, not once a day. Another session may have spent the
account since the last reading. Where each harness records it is in
[reading usage](references/reading-usage.md); read that before writing an adapter.

- Remaining is 100 minus the percent used. An account with two windows (a short one and a weekly
  one) is eligible only when both are above the floor. The lower one decides.
- A harness that exposes no usage is eligible until it fails with a limit signal. Do not guess a
  number for it.
- A reading whose window has already reset is stale. Read it again, or treat that window as full.

## Floors and limit failures

- An account at or below its floor gets no new work. Work already running on it continues.
- A worker that fails with a usage-limit signal marks its account exhausted:
  - until the reset time the signal names;
  - or, when it names none, until the reset in the latest usage reading for the window at its
    floor;
  - or, when there is neither, for the configured default wait. A weekly window does not clear in
    an hour, so a default wait never overrides a known later reset.
- A reset given relative to now ("resets in 3h") becomes a clock time when it is read.
- A worker that stops at a limit dialog, waiting for the person instead of exiting, has hit a
  limit too. Mark the account and stop the worker. Never answer an offer to buy credits or
  upgrade; only the person may spend money.
- An overloaded or server error is not a limit. Retry it without marking the account.
- After marking, dispatch the task again through the same choice. The next account in the order
  takes it.

## When every account is at its floor

The task waits; it has not failed.

- Find the earliest reset among the accounts eligible for this task, not among all accounts.
- Mark the task as waiting for that reset, with the time, and wake then to dispatch it again.
- Report it as waiting. A task marked failed gets retried, escalated, or dropped by whatever reads
  the status. None of those is right for work that only needs the window to reset.
- Do not lower a floor or take a reserve to get the task running. Change those only in config,
  when the person decides to.

## A reserve

A caller can hold back one account, or part of one, for its own work. For example, a supervisor
keeps the account it merges with.

- A reserved account never receives worker tasks, whatever its remaining usage.
- A partial reserve raises that account's floor for workers. The caller alone spends below it.
- The reserve is the caller's config. This skill only honors it.

## What this does not cover

- A dispatcher program, and the claim and sweep rules of any one supervisor.
- Which model passes which kind of work. Measure that with the `eval-suites` skill, and route each kind
  to the cheapest model whose cases pass.
