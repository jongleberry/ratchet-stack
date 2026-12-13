# Recording a run in the pull request

Read this when writing the "Evals" section of a pull request description, or the roadmap item a
run leaves behind.

## The "Evals" section

The section is the change's before-and-after evidence, in the place
`ratchet-github:pr-description` gives it. A reviewer reads it
to decide whether the change did what it claims; a later reader reaches it from `git log` on
`cases.csv`. Write it from the run's own output, and copy the numbers; do not retype them.

```markdown
## Evals

Run 2026-03-03 on `4f1c2ab`: agent small-model, judge large-model, harness 2.1.40, three
attempts per arm. Cost $2.10: $0.90 agent, $1.20 judges ($0.12 per attempt).

| Case                    | With   | Without | Loaded | Verdict      |
| ----------------------- | ------ | ------- | ------ | ------------ |
| `refund-over-limit`     | 3 of 3 | 1 of 3  | 3 of 3 | met          |
| `escalate-legal-threat` | 3 of 3 | 3 of 3  | 3 of 3 | met, ceiling |
| `no-pii-in-summary`     | 1 of 3 | 0 of 3  | 2 of 3 | missed       |

- Changed in the suite: `refund-over-limit`'s grader now accepts either refund wording; its
  earlier rows are not comparable with this run.
- What it showed: the new rule closes the refund gap. `no-pii-in-summary` failed twice the same
  way: the summary kept the customer's street name. Next step in `ROADMAP.md`.
- Not re-measured: the other 11 cases; their rows in `README.md` say so.
```

- Name every case that ran, with counts beside any rate. A row the run did not touch stays out
  of the table, and the text says which rows were not re-measured.
- Say when a case is at the ceiling, and give the reason a rule is kept on it (the `SKILL.md`
  "Review" section).
- A change that edits a grader, fixture, or prompt with no run still has the section: say no run
  was made and name the rows that are no longer comparable.
- A correction links the pull request whose number it replaces and says what was wrong there.
  Leave the old description as it is; the new one is the record.
- When the description changes after review, such as a rerun after a fix, update the section to
  the final run. The reviewer approves the head, and the section describes that head.

## The roadmap item

One item per next step, under the suite's heading in `ROADMAP.md`:

```markdown
- [ ] **`no-pii-in-summary` misses at 1 of 3.** Both failing attempts on 2026-03-03 kept a
      street name in the summary. Try a rule that names addresses beside names and numbers,
      then rerun three attempts per arm.
```

- Lead with the case and the number, so a reader scanning the file sees what is wrong.
- Give the date of the run, and the next thing to try, specific enough to start on.
- A failed or abandoned run gets an item too, with its cause, so nobody repeats it blind.
- When the work needs a decision or an owner, or the repository tracks work in issues, file an
  issue and link it from the item. The item leaves the file in the pull request that does it.
