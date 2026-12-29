---
name: pr-description
description: You must load this before you answer or act when opening or updating a pull request, writing its title or body, or reviewing a branch or pull request before it merges, including whether its description's claims (tests run, fixed, now works) match the diff. Write a pull request description that stands without the diff - the problem, the change, the impact, and before/after evidence.
---

# Pull request descriptions

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults. Use the
repository's pull request template when it has one, and fit these points into it. Before you post the body with `gh pr create` or `gh pr edit`, read
[pull requests](../pull-requests/SKILL.md), "Post a body": where to write the file, and how to check it.

A description is read by a reviewer deciding what to check, and later by someone asking why the
code is this way. Build it from the final diff, not from the plan.

## What to write

1. **Problem.** What was wrong or missing, and who it affected. One or two sentences. Under it,
   **related issues**: name each issue this closes, and each it only partly does (`Refs #N`, what
   remains, no closing keyword; N is an open issue, not a pull request). When it closes and
   refs none, say why in one plain line: the person asked for it directly in this session (an
   interactive session only; never invent an issue), or a scheduled or automated run produced it
   (name the run). GitHub reads a closing keyword without its sentence: "No issue to close: #12"
   closes #12 on merge, even when #12 is a pull request. Write "No linked issue.", and look for
   this in a review. See [related issues](references/related-issues.md).
2. **Change.** What the pull request does, at the level of behavior.
3. **Impact.** What is different after merge, for each group it touches: users, developers (what
   they must now do differently), operators, callers, and CI, release, or review. State the blast
   radius: which services, packages, routes, jobs, or tables change, and which do not.
4. **Before and after.** Show the difference as evidence: a real run for a change in behavior,
   before and after screenshots or a video for a change to an interface, and a table, not a list,
   for the cases it compares.
5. **Rollout and risk**, when they apply: a migration, a flag, an order of deploys, how to revert.
6. **Trade-offs**, when the change has any: every choice that gave something up, including those
   you settled alone and thought too small for a reviewer to question: a reviewer cannot push
   back on a cost they cannot see. Use a table, not a list: one row per choice, with the options
   and what each costs. When the choice was decided, a Decision column says which option won,
   why, and **User:** or **Agent:**. Leave out what only one option could satisfy.
7. **Decisions**, as a checklist (`- [x]`), each marked **User:** or **Agent:**, per
   `status-reports`' "Record who decided". List each decision once: one that settled a trade-off
   stays in that row's Decision column, so this list holds the decisions that gave nothing up.
   Leave the section out when it would be empty. See [examples](references/examples.md),
   "Trade-offs and decisions".
8. **Provenance**, last, when an agent wrote the change; see "Provenance" below.

## Show one real run

When the change alters what a command, endpoint, screen, or job does, show one real run of it
from the point of view of a customer or user: what they had, what they did, and what they got
back, before and after the change.

- Take the example from a real scenario: the business case or the report that led to the
  change, with realistic names and data. Not a contrived fixture with `foo` and `bar`: that shows
  a code path ran, not that the feature does what its user needs. Replace anything private.
- The reader should be able to tell from the description alone how the feature works, so a
  feature built wrongly is caught before merge.
- Show the inputs and outputs themselves, in code blocks. A change to an interface attaches
  screenshots of each state it changes, before and after, or a video when the change is motion
  or a flow a still cannot show. Read [screenshots and video](references/screenshots-and-video.md)
  to capture and attach them.
  A table, a checklist, or a sentence such as "now reports 2 instead of 4" summarizes a run
  and does not replace it. A table may sit beside the run when there are several cases.
- Copy the output; do not retype or tidy it. Cut a long output only with a visible marker, and
  keep the lines that differ. When the behavior was not run, say so; write no output that was
  not produced.
- A change with no behavior to run, such as documentation or a dependency bump, has none to
  show. For a performance change, the measured numbers and method are the evidence.

## Before and after tables

Use a table whenever the change moves something a reader can compare.

| Kind of change | Columns                                             |
| -------------- | --------------------------------------------------- |
| Behavior       | Case, before, after                                 |
| Performance    | Measure, before, after, how it was measured         |
| API or schema  | Field or endpoint, before, after, who must change   |
| Flag or config | Flag, default, what it turns on, the paths it gates |
| User interface | State, before and after screenshots                 |

- Give measured numbers with the method and sample size. Do not claim a speedup without them.
- For each flag, say what it covers and what happens when it is off. A reviewer needs to know
  which code paths the flag does not protect.
- Keep one row per case. Leave out rows that did not change, except a case a reviewer would
  worry about: show that one as unchanged.

## Detail the change warrants

- When a request or event crosses components, add a Mermaid `sequenceDiagram` of the new flow.
  Use a `flowchart` for decision logic.
- Say when the change takes effect: the flag, plan, environment, or rollout step that turns it
  on, and whether current deployments already meet it.
- For a cost change, give the direction and scope. Label each figure measured or estimated, with
  the workload and assumptions. Say unmeasured when there is no defensible figure.
- For a schema change, list the tables, columns, constraints, and indexes added, removed, and
  changed, and which readers and writers change with them.
- Put long inventories, secondary diagrams, and calculations in a collapsed `<details>` block.
  Keep the problem, the main table, and material risks outside it. Leave a blank line after
  `</summary>` and before `</details>`, or the Markdown inside does not render.
- A one-line fix needs only prose.

Read [examples](references/examples.md) when choosing between a table, a diagram, and prose.

## When CI caught what local checks missed

Add a short section only when a CI failure was traced to a local check that was skipped, or one
that passed locally in a different scope. Link the first failing run and its commit, say what was
run locally and why it missed the failure, and name the correction. Keep the section after CI
turns green. An outage or a failure that can only happen in CI is not a gap; do not record one.

## What to leave out

- Routine passing checks. "Tests pass" and "lint is clean" are what CI reports. Mention a check
  only when it is new, was skipped, or is the evidence for a claim.
- A file-by-file narration of the diff.
- The history of the work: abandoned attempts, the order things were done in, the conversation
  that led here.
- Anything private when the repository is public.

Say plainly what was not done or not verified. A known gap stated in the description costs less
than one found in review.

## Provenance

When an agent wrote the change, end the description with a collapsed "Provenance" block. A
reviewer weighs a change by what produced it and where it was checked, and a later reader can
find the session that holds the reasoning.

- **Verified in:** the environment the checks ran in, and what it does not cover, such as a
  local database with a prepared fixture and no production data.
- **Agent:** the agent and its model, and the session name or id. The model is the agent's own
  claim, which nothing in the pull request can prove; say so.
- **Harness:** the tool the agent ran in, such as Antigravity, the Claude Code CLI, or the
  Claude Code desktop app. The same model behaves differently in each.
- **Branch or worktree** the work was done in.

Leave out the machine's hostname, the account's username, and absolute paths: they are private
detail, and say nothing a reviewer needs. A repository that wants them says so in its
`AGENTS.md`.

Read [examples](references/examples.md), "Provenance block", for one.

## Scope

When work is split across pull requests, say in each description what the other parts are and in
what order they land; whether to split or stack is in the `pull-requests` skill.

## Title

Say what changes, in the imperative, in under about 70 characters: "Fix the retry on a
timed-out upload". Not the ticket number alone, and not a vague verb such as "Update".
