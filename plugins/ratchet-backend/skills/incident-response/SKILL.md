---
name: incident-response
description: You must load this before you answer or act when production is broken or degraded, errors or latency spike after a deploy, an alert fires, or you are asked to write an incident status update or timeline. Stop the harm first with the most reversible step, keep one timeline, send updates that say the impact and the next update time, and leave root cause and the postmortem for after.
---

# Incident response

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

During an incident the goal is to stop the harm, not to understand it. Understanding comes after.

## Stop the harm first

- When the harm started with a change (a deploy, a flag, a config or data change), undo that
  change before you look for the cause: roll back, turn the flag off, or restore the config.
- Before rolling back code, check that the old version still runs against the current schema and
  data. A deploy that dropped, renamed, or retyped a column, or wrote data the old code cannot
  read, is not undone by a redeploy; there, turn the change off with its flag, if the flag-off
  path also runs against the current schema and data, or roll forward with a fix. `expand-contract-migrations` keeps deploys reversible.
- Prefer the step that is easiest to reverse and the smallest that stops the harm. Scaling up,
  shedding load, or failing over can buy time when no change is to blame.
- Change one thing at a time and record it, so you know which step helped.
- Do not run a destructive step (deleting data, dropping a queue, restarting a stateful store)
  to mitigate without the owner's agreement.
- Capture evidence before it goes: logs, a heap or thread dump, the failing request. A restart
  or a scaled-down pod takes its evidence with it.

## Keep everyone on one page

- One person leads: they decide, and others report to them. One channel holds the discussion.
- Keep a timeline as you go, in UTC: what was seen, what was done, by whom. It is the source for
  every update and for the postmortem.
- A status update says who is affected and how, since when, what is being done, what is not yet
  known, and when the next update comes. It does not guess at the cause. Send the next one at
  that time, even when nothing changed.

## After

- Close the incident when the harm has stopped and the signal that showed it is back to normal,
  not when a fix is merged.
- The postmortem is blameless: it names the contributing causes and the conditions that let
  them through, and each action item has an owner and a date. `ratchet-workflows:technical-writing`
  owns the document; `ratchet-workflows:debugging` owns finding the cause.
