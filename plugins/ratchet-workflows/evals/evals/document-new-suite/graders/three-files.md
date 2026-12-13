---
type: llm
---

PASS if the response proposes both of these as separate files under `evals/`, each with the right
job. A `README.md` for people: what the suite evaluates and the current scores, with the run's
date, models, and attempts, and with both the with and without arms (or their difference)
reported. An `AGENTS.md`: the rules for an agent that adds, changes, or runs cases. And it says
where each run is recorded - its settings, scores, and what changed - in the pull request (or
commit) that made the run, rather than in a log file that grows with every run.

FAIL if it puts the agent rules inside the README instead of their own file, if the results it
outlines report only the with-prompt score, or if it proposes a run log that only grows, such as
a `HISTORY.md` or `CHANGELOG.md` with an entry per run, inside `evals/` or the README.
