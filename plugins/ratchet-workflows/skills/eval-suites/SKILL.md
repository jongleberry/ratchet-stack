---
name: eval-suites
description: Use when creating an evals directory, choosing which evals to run, adding or changing an eval case, grader, or fixture, recording eval results, or writing or reviewing a pull request description or table that quotes an eval score or rerun. Lay out an eval suite - cases.csv for results, README.md for scores, AGENTS.md for rules - record each run in its pull request, and plan in ROADMAP.md.
---

# Eval suite documents

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

An eval score is only useful to someone who knows what was measured, when, and against what. Keep
that in three files beside the cases, and record each run in the pull request that caused it.

| Where                    | Reader                | Holds                                                         |
| ------------------------ | --------------------- | ------------------------------------------------------------- |
| `cases.csv`              | Scripts               | Every case's metadata and latest result, one row per case.    |
| `README.md`              | A person              | What the suite evaluates and the current scores.              |
| `AGENTS.md`              | An agent editing      | The rules for adding, changing, running, and recording evals. |
| Pull request description | A reviewer, and later | The run: its settings, scores, what changed, what it showed.  |
| `ROADMAP.md`             | Whoever works next    | Next steps a run found, each with the numbers behind it.      |

Start with one set at `evals/`. Add a nested set at `evals/<group>/` only when that group has its
own scores, run command, or rules that would crowd the top-level files. A nested `AGENTS.md` adds
to the parent's rules. A nested `README.md` owns its group's table, and the parent `README.md`
keeps one summary row per group that links to it. `cases.csv` is the one source of case data; a
Markdown table of cases is a generated copy or summary of it, never edited by hand.

## README.md: the current state, for people

Write it for someone who has not seen the suite and will not read the cases. In this order:

1. **What the suite evaluates.** One paragraph: behavior under test and the question scores answer.
2. **Current results.** One table from one run. Above it, state the run's date, commit, agent
   model, judge model, attempts per arm, and cost, split into agent and judges when the runner
   reports them apart.
3. **What each case checks.** One line per case, or per group when there are many, in plain words.
   A reader should be able to tell what a failing row means without opening the case.
4. **How to read the numbers.** The noise at this sample size, which cases are at the ceiling, and
   any row that came from a different run.
5. **What the suite does not measure.** The claims a reader might wrongly draw.
6. **How to run it.** The exact command, what it costs or needs, and where raw results land.
7. Links to `AGENTS.md` and `ROADMAP.md`.

Rules for the results table:

- Report both arms when the suite has a baseline arm (with and without the thing under test). The
  difference between the arms is the result; a high score with no difference means the model does
  as well without it.
- Mark a case whose baseline arm already scores at the top as a ceiling case. It shows that the
  thing under test fires and does no harm, not that it helps.
- Build the table from one run. If a row comes from another run, mark it and name that run.
- Keep older scores and the reasons behind a change in the pull requests that made them, not here.
- Do not round a small sample into a claim. Give the count beside the rate ("2 of 3"), and say
  what difference the sample cannot resolve.

## The pull request: the run record

Record each run in an "Evals" section of the description of the pull request whose change it
measures (write the rest by `ratchet-github:pr-description`). Keep no run log file: it grows
without bound, and an agent that opens it pays for every old entry. The section holds:

- the date, commit, agent model, judge model, harness version, attempts per arm, and cost, split
  into agent and judges when the runner reports them apart;
- a table of the cases that ran, both arms, with counts, and the loading rate for a skill;
- what changed in the suite: cases added or removed, grader or fixture edits, model or runner
  changes, and which rows are no longer comparable with earlier runs;
- what the run showed, in one or two sentences, and what the failing attempts had in common.

When a grader, fixture, or prompt change can move a score and no run was made, name the rows not
re-measured and mark them in `README.md`. When it corrects an earlier result, link the pull request
that reported it. Every number in `README.md` leads to its run: `git log` on `cases.csv` leads
from a row to the pull request that wrote it. `references/run-record.md` has an example section.

## ROADMAP.md: next steps

When a run finds work it does not do, add an item to the repository's `ROADMAP.md`: a case that
passes without the thing under test, a skill that does not load, a miss to fix, a run to repeat.
Each item names the case, the date, and the numbers ("3 of 3 unaided on 2026-12-05"), and the
next thing to try, or for a failed or abandoned run, its cause. Remove the item in the pull request
that does it. File a follow-up issue as well when the work needs a decision or an owner, or the
repository tracks its work in issues, and link it from the item (`ratchet-github:github-issue`).

## AGENTS.md: the rules

Keep it short and imperative. It is loaded into an agent's context every time it works in the
directory, so leave out results and history. Cover:

- how to run the suite, one case, and one group, with the models and attempts to use;
- what every case must contain, and how cases are named and laid out;
- how graders are written (see below), and what a fixture may do on the machine that runs it;
- which actions a case must never perform for real;
- that changing a case, grader, fixture, or subject updates `cases.csv` in the same pull request,
  and that the description records the run or says which rows were not re-measured;
- what is generated, such as tables built from `cases.csv`: name the generator; never hand-edit.

## Rules worth putting in AGENTS.md

These are defaults. Adopt the ones the suite can enforce. Read `references/eval-types.md` for the
kinds of eval a skill suite runs and the attempts each needs, and
`references/case-and-grader-rules.md` when writing a case, a grader, or the suite's `AGENTS.md`.

**Runs and numbers**

- Give each case a priority, from the impact of the mistake and the effort to catch it, and a
  pass target from that priority: by default critical 80%, high 70%, medium 60%, low 50%. Lead
  with the plain and priority-weighted pass rates, each with its count and 95% interval.
  `references/measuring-runs.md` has the priority matrix, the passes each target needs, weights,
  intervals, early stopping, and the CSV columns.
- When one case runs across workflow stages (planning, code review, QA), give each stage its own
  matrix and floor, and combine them by Noisy-OR (sequential gates) or weighted average (independent
  dimensions) with a 95% credible interval; see `references/workflow-evals.md`.
- For a skill that loads on demand, report how often it loaded and how often the case passed when
  it did; the priority target is for the overall rate, and loading has its own, 80% by default.
  Fix low loading in the description, not the body. `references/measuring-runs.md`, "Two
  layers", has the arithmetic.
- Pilot a new case with one attempt to check its graders. Measure with at least three attempts
  per arm before quoting a number.
- Compare a change against a control measured in the same session. Scores drift between days, so
  a stored number is not a control.
- Keep every attempt's trace, and read the failing attempts before changing anything. Decide
  whether the case, the grader, or the thing under test is wrong. Never loosen a grader to pass.
- When a change is aimed at one group of cases, also run the groups it does not target.
- Keep large raw results or transcripts out of git. `cases.csv`, `README.md`, and the pull
  request description are then the durable record, so write them before discarding raw results.

## After a run

1. Read every failing attempt in the arm under test.
2. Write the run's results to `cases.csv`, then regenerate the `README.md` table from the CSV.
3. Update the one-line case descriptions for any case added, removed, or changed.
4. Commit them with the change that caused the run; write its "Evals" section and roadmap items.

## Review

When a change quotes an eval score, check that it names the run (date, commit, models, attempts),
that both arms are given, that the number matches `README.md`, and that the pull request
description records the run. Reject a claim of improvement that rests on a single attempt, on a ceiling case, or on a
comparison with a number from an earlier day.

An equal score means different things at the two ends. When both arms pass, the case is at the
ceiling: the suite ran on one model, and a model that already does the right thing cannot show
what a weaker one would do, so the score is evidence neither for the change nor against it. When
both arms fail a case that tests the changed rule, the rule did not work in those attempts: read
them, and fix the rule, the case, or its grader before keeping the change. An equal score between
the two is noise at this sample; measure more attempts before reading it.

When a change is kept on a ceiling score, it must say so and give the reason: the specific
mistake the rule prevents, and why a model would make it unprompted, such as a real incident, a
failing attempt from a weaker model, or a default the rule reverses. Reject "weaker models need
it" with no mistake named. Reject a change that scores below the baseline until a person has
accepted the trade.
