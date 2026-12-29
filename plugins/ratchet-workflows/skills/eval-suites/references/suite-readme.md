# The suite's README.md

Read this before writing, updating, or reviewing a suite's `README.md`, or its results table.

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
