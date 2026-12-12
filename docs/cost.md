# Reduce cost per successful change

A cheap attempt can be expensive if a reviewer has to redo it. Compare the total tokens,
retries and human interventions it takes to get an accepted result.

## Give the worker a bounded question

For an order export, deciding which orders belong in the file needs product judgment.
Once someone defines that rule, comparing the exported IDs with a known set is routine.
Write that comparison once. A worker can now run it and report only missing or duplicate IDs.

1. **Choose a representative case.** Include a failure the agent must catch, such as two
   orders with the same timestamp on opposite sides of a page boundary.
2. **Try the smallest candidate model.** Give it the requirement, relevant files and the
   expected evidence. Use the same [eval](../evals/README.md) and review standard across models.
3. **Inspect failures.** If the worker repeatedly searches for the same information, supply a
   targeted query or a scoped lesson. If the decision still exceeds its capabilities, give
   that decision to a stronger model.
4. **Rerun the case.** Keep the cheaper approach only when it preserves quality. Track reverts
   and escaped defects alongside token use.

## Keep routine work out of the conversation

[ratchet-workflows](../plugins/ratchet-workflows) guides planning, delegation and reporting.
Ask for a reproducible test, a small sample export and a short account of remaining uncertainty.
A person can inspect those artifacts asynchronously. A second worker can reproduce the result
without inheriting the first worker's entire conversation.

Install only the skills a worker needs. Every available skill description competes for context.
Use [impact analysis](verification.md) to narrow the files and tests, and let
[PR Shepherd](delivery.md) summarize changing GitHub state.

When local transcripts are available, [Skill Induction](https://github.com/jongleberry/skill-induction)
can rank repeated failures, retries and polling. Pick one expensive pattern, change the tool or
instructions, and measure the next comparable runs. For sessions you cannot inspect, ask agents
to [record friction as it happens](learning.md).

[All workflows](README.md)
