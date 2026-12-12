# Turn friction into shared knowledge

A reviewer discovers that two orders can share a timestamp. The next agent implementing
pagination should know that before it chooses a cursor, even if it runs in another harness.

```mermaid
flowchart TD
  A[Worker or reviewer] -->|Records friction| B[Agent Blackboard]
  B -->|Distill recurring reports| C[Verify the cause]
  A -->|Supplies a reproducer| C
  C -->|Repository fact| D[Agent Learnings]
  C -->|Repeatable failure| E[Test or static check]
  C -->|General decision| F[Skill and eval case]
  D -->|Recall before work| A
  E -->|Run on changes| A
  F -->|Guide implementation and review| A
```

## Capture the signal while it is clear

[Agent Blackboard](https://github.com/jongleberry/agent-blackboard) records session events.
Ask the worker to describe what it tried, what surprised it and what evidence remains.
A short entry can preserve the reason for a retry that would be hard to reconstruct from
a long or inaccessible transcript.

> The export dropped an order at the page boundary. Both rows had the same timestamp.
> The two-row fixture reproduces it with a page size of one.

A report is a lead. A maintainer or a [Supervisor sweep](https://github.com/jongleberry/supervisor/blob/main/docs/journal.md)
can group related entries, verify the failure and route a fix to its owner.

## Put the fix where the next agent will find it

- **Local knowledge.** Save the verified ordering constraint, affected paths and reproducer in
  [Agent Learnings](https://github.com/jongleberry/agent-learnings). Developers and reviewers
  can both recall it before touching the query. A verified review finding can go there directly.
- **Executable behavior.** Keep the two-row fixture as a regression test. If the failure has a
  reliable static signature, add a [check](verification.md) that explains the fix.
- **Judgment.** When the lesson applies across repositories, remove private details and teach
  the decision in the relevant skill. Add an [eval case](../evals/README.md) and check whether
  a worker and reviewer can now spot the missing tie breaker.

## Close the loop

On the next pagination change, check whether the worker retrieved the lesson and whether
the fixture caught a broken cursor. If the same review comment comes back, investigate
whether the lesson was missing, hard to find or wrong.

Schedule a maintenance pass to compare saved lessons with current code, consolidate duplicates
and retire obsolete advice. Keep evidence with each correction so future agents can verify it.

[Agent Journaling](../plugins/agent-journaling) supplies the prompts for when to recall,
record, distill and promote lessons. Use either service independently, combine them with
these skills, or define your own triggers.

[All workflows](README.md)
