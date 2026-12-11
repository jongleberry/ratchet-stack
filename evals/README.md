# Evals

**Does an agent that has a plugin follow each skill's guidance on a realistic request?**

Each case gives an agent a request a person would make, such as "review this diff", without
naming a skill. Graders check that the agent loaded the right skill and that its answer made the
decision the skill asks for. The same case run without the plugin shows whether the skill was
needed.

## Headline

<!-- evals:headline -->

- **260 cases** across 62 skills.
- **With the plugin:** mean score 0.87.
- **Without it:** mean score 0.37, over the 258 cases measured both ways.
- **201 cases** are ones the model fails unaided. The other 57 it already gets right: 10 check that a skill stays out of the way, and 47 show at most that the skill loads.
- **227 of 260 cases** meet their target: critical 4 of 5, high 32 of 39, medium 167 of 189, low 24 of 27. The rows come from different runs, and a row with fewer attempts than planned stopped early: read it as a verdict, not a rate.
- **Loading** is counted for every case of 61 of 62 skills, and 45 of those load in at least 80% of attempts. For 1 more it is counted for some cases only, which does not show the skill meets the target. Under it on what was counted: `agent-coordination`, `debugging`, `deciding-or-asking`, `github-actions-authoring`, `implementing-changes`, `journal`, `llm-calls`, `planning`, `postgres-node-performance-tuning`, `pull-requests`, `recall`, `resuming-work`, `review-ci-logs`, `service-boundaries`, `skill-authoring`, `status-reports`, `typescript-authoring`.

<!-- /evals:headline -->

**Most scores below were measured before the split on 2026-11-26, when the skills were one
plugin of 51.** A case now runs with only its skill's plugin installed, 11 to 15 skills. Each
row's run date is in `cases.csv`, and "Where each row comes from" in [EVALS.md](EVALS.md) names
the cases run since; see "`jong-skills` becomes four plugins" in [HISTORY.md](HISTORY.md).

Agent Sonnet, judge Opus, three attempts per case unless [EVALS.md](EVALS.md) says a row
comes from a run with more. A score is the share of graders that passed,
averaged over attempts.

## By plugin

A plugin's scores are means over its cases measured both ways, as in the headline, so a skill with more cases weighs more. "Loaded"
counts every attempt of the plugin's cases that has a loading count.

<!-- evals:plugins -->

| Plugin              | Skills | Cases | With plugin | Without plugin | Already right unaided | Loaded                                    | Met target |
| ------------------- | ------ | ----- | ----------- | -------------- | --------------------- | ----------------------------------------- | ---------- |
| `agent-journaling`  | 5      | 32    | 0.55        | 0.35           | 3                     | 35 of 90, under 80%                       | 12 of 32   |
| `ratchet-backend`   | 19     | 86    | 0.95        | 0.39           | 23                    | 234 of 255                                | 84 of 86   |
| `ratchet-code`      | 12     | 44    | 0.95        | 0.31           | 6                     | 124 of 132                                | 42 of 44   |
| `ratchet-github`    | 11     | 59    | 0.88        | 0.32           | 10                    | 162 of 189                                | 54 of 59   |
| `ratchet-workflows` | 15     | 39    | 0.82        | 0.46           | 15                    | 85 of 114, from 36 of 37 cases, under 80% | 35 of 39   |
| All                 | 62     | 260   | 0.87        | 0.37           | 57                    | 640 of 780, from 253 of 254 cases         | 227 of 260 |

<!-- /evals:plugins -->

## By skill

Grouped by plugin.

<!-- evals:groups -->

| Skill                              | Plugin              | Cases | With plugin | Without plugin | Already right unaided | Loaded                               | Met target |
| ---------------------------------- | ------------------- | ----- | ----------- | -------------- | --------------------- | ------------------------------------ | ---------- |
| `distill`                          | `agent-journaling`  | 2     | 1.00        | 0.38           | 0                     | 6 of 6                               | 2 of 2     |
| `journal`                          | `agent-journaling`  | 16    | 0.29        | 0.39           | 2                     | 0 of 45, under 80%                   | 1 of 16    |
| `promote-learnings`                | `agent-journaling`  | 7     | 1.00        | 0.31           | 0                     | 21 of 21                             | 7 of 7     |
| `recall`                           | `agent-journaling`  | 6     | 0.50        | 0.33           | 1                     | 5 of 15, under 80%                   | 2 of 6     |
| `skill-feedback`                   | `agent-journaling`  | 1     | 0.83        | 0.00           | 0                     | 3 of 3                               | 0 of 1     |
| `bounded-iteration`                | `ratchet-backend`   | 11    | 0.95        | 0.12           | 0                     | 31 of 33                             | 11 of 11   |
| `error-handling`                   | `ratchet-backend`   | 3     | 1.00        | 0.33           | 1                     | 9 of 9                               | 3 of 3     |
| `event-handlers`                   | `ratchet-backend`   | 1     | 1.00        | 0.17           | 0                     | 3 of 3                               | 1 of 1     |
| `expand-contract-migrations`       | `ratchet-backend`   | 3     | 1.00        | 0.89           | 2                     | 9 of 9                               | 3 of 3     |
| `feature-rollout`                  | `ratchet-backend`   | 3     | 1.00        | 0.33           | 1                     | 9 of 9                               | 3 of 3     |
| `glide-mq`                         | `ratchet-backend`   | 9     | 0.98        | 0.48           | 3                     | 27 of 27                             | 9 of 9     |
| `http-api-design`                  | `ratchet-backend`   | 4     | 1.00        | 0.17           | 0                     | 12 of 12                             | 4 of 4     |
| `infrastructure-as-code`           | `ratchet-backend`   | 2     | 1.00        | 0.00           | 0                     | 6 of 6                               | 2 of 2     |
| `list-reads`                       | `ratchet-backend`   | 5     | 0.90        | 0.67           | 2                     | 10 of 12                             | 5 of 5     |
| `llm-calls`                        | `ratchet-backend`   | 3     | 0.89        | 0.44           | 1                     | 7 of 9, under 80%                    | 3 of 3     |
| `node-postgres-transactions`       | `ratchet-backend`   | 1     | 1.00        | 0.00           | 0                     | 3 of 3                               | 1 of 1     |
| `postgres-locking`                 | `ratchet-backend`   | 12    | 0.93        | 0.39           | 4                     | 31 of 33                             | 11 of 12   |
| `postgres-node-performance-tuning` | `ratchet-backend`   | 8     | 0.90        | 0.48           | 2                     | 19 of 27, under 80%                  | 7 of 8     |
| `postgres-partitioning-uuid-v7`    | `ratchet-backend`   | 6     | 0.89        | 0.39           | 1                     | 16 of 18                             | 6 of 6     |
| `postgres-schema-design`           | `ratchet-backend`   | 8     | 1.00        | 0.50           | 3                     | 24 of 24                             | 8 of 8     |
| `rate-limiting`                    | `ratchet-backend`   | 1     | 1.00        | 1.00           | 1                     | 3 of 3                               | 1 of 1     |
| `service-boundaries`               | `ratchet-backend`   | 2     | 0.83        | 0.67           | 1                     | 4 of 6, under 80%                    | 2 of 2     |
| `structured-logging`               | `ratchet-backend`   | 3     | 0.94        | 0.00           | 0                     | 8 of 9                               | 3 of 3     |
| `webhooks`                         | `ratchet-backend`   | 1     | 1.00        | 1.00           | 1                     | 3 of 3                               | 1 of 1     |
| `interface-feedback`               | `ratchet-code`      | 3     | 1.00        | 0.44           | 1                     | 9 of 9                               | 3 of 3     |
| `lint-rule-authoring`              | `ratchet-code`      | 1     | 1.00        | 0.00           | 0                     | 3 of 3                               | 1 of 1     |
| `native-app-architecture`          | `ratchet-code`      | 3     | 0.94        | 0.00           | 0                     | 9 of 9                               | 3 of 3     |
| `npm-publishing`                   | `ratchet-code`      | 3     | 1.00        | 0.54           | 0                     | 9 of 9                               | 3 of 3     |
| `package-json-checklist`           | `ratchet-code`      | 4     | 0.92        | 0.34           | 0                     | 11 of 12                             | 4 of 4     |
| `playwright-authoring`             | `ratchet-code`      | 4     | 1.00        | 0.25           | 1                     | 12 of 12                             | 4 of 4     |
| `react-app-structure`              | `ratchet-code`      | 5     | 1.00        | 0.57           | 2                     | 15 of 15                             | 5 of 5     |
| `rust-authoring`                   | `ratchet-code`      | 1     | 1.00        | 0.00           | 0                     | 3 of 3                               | 1 of 1     |
| `static-analysis-checklist`        | `ratchet-code`      | 2     | 0.83        | 0.42           | 0                     | 5 of 6                               | 2 of 2     |
| `static-code-analysis`             | `ratchet-code`      | 2     | 0.95        | 0.41           | 0                     | 6 of 6                               | 2 of 2     |
| `test-authoring`                   | `ratchet-code`      | 12    | 1.00        | 0.31           | 2                     | 36 of 36                             | 12 of 12   |
| `typescript-authoring`             | `ratchet-code`      | 4     | 0.61        | 0.00           | 0                     | 6 of 12, under 80%                   | 2 of 4     |
| `dependabot`                       | `ratchet-github`    | 4     | 1.00        | 0.50           | 1                     | 12 of 12                             | 4 of 4     |
| `git-commit-checklist`             | `ratchet-github`    | 6     | 0.97        | 0.22           | 1                     | 17 of 18                             | 6 of 6     |
| `github-actions-authoring`         | `ratchet-github`    | 13    | 0.77        | 0.23           | 2                     | 28 of 39, under 80%                  | 10 of 13   |
| `github-ci-operations`             | `ratchet-github`    | 7     | 0.92        | 0.26           | 1                     | 24 of 27                             | 7 of 7     |
| `github-issue`                     | `ratchet-github`    | 5     | 0.93        | 0.20           | 0                     | 18 of 18                             | 5 of 5     |
| `github-repository-settings`       | `ratchet-github`    | 3     | 1.00        | 0.33           | 0                     | 9 of 9                               | 3 of 3     |
| `pr-description`                   | `ratchet-github`    | 6     | 0.97        | 0.22           | 1                     | 20 of 21                             | 6 of 6     |
| `pull-requests`                    | `ratchet-github`    | 5     | 0.77        | 0.33           | 1                     | 10 of 15, under 80%                  | 4 of 5     |
| `review-ci-logs`                   | `ratchet-github`    | 5     | 0.70        | 0.47           | 2                     | 9 of 15, under 80%                   | 4 of 5     |
| `triage-codex-security`            | `ratchet-github`    | 2     | 1.00        | 0.64           | 0                     | 6 of 6                               | 2 of 2     |
| `upstream-contributions`           | `ratchet-github`    | 3     | 1.00        | 0.72           | 1                     | 9 of 9                               | 3 of 3     |
| `agent-coordination`               | `ratchet-workflows` | 2     | 0.67        | 1.00           | 2                     | 2 of 6, under 80%                    | 2 of 2     |
| `agent-rules`                      | `ratchet-workflows` | 3     | 0.89        | 0.11           | 0                     | 8 of 9                               | 3 of 3     |
| `change-review`                    | `ratchet-workflows` | 1     | 1.00        | 1.00           | 1                     | 3 of 3                               | 1 of 1     |
| `debugging`                        | `ratchet-workflows` | 2     | 0.70        | 1.00           | 2                     | 0 of 3, from 1 of 2 cases, under 80% | 2 of 2     |
| `deciding-or-asking`               | `ratchet-workflows` | 1     | 0.17        | 0.33           | 0                     | 0 of 3, under 80%                    | 0 of 1     |
| `documentation`                    | `ratchet-workflows` | 3     | 0.94        | 0.56           | 1                     | 8 of 9                               | 3 of 3     |
| `evals`                            | `ratchet-workflows` | 5     | 1.00        | 0.20           | 0                     | 15 of 15                             | 5 of 5     |
| `implementing-changes`             | `ratchet-workflows` | 1     | 0.50        | 1.00           | 1                     | 0 of 3, under 80%                    | 1 of 1     |
| `planning`                         | `ratchet-workflows` | 6     | 0.81        | 0.28           | 1                     | 11 of 15, under 80%                  | 5 of 6     |
| `resuming-work`                    | `ratchet-workflows` | 1     | 0.50        | 1.00           | 1                     | 2 of 3, under 80%                    | 0 of 1     |
| `revisit-followups`                | `ratchet-workflows` | 1     | 1.00        | 0.00           | 0                     | 3 of 3                               | 1 of 1     |
| `skill-authoring`                  | `ratchet-workflows` | 2     | 0.58        | 0.00           | 0                     | 4 of 6, under 80%                    | 1 of 2     |
| `status-reports`                   | `ratchet-workflows` | 4     | 0.79        | 0.75           | 3                     | 9 of 15, under 80%                   | 4 of 4     |
| `technical-writing`                | `ratchet-workflows` | 3     | 0.83        | 0.00           | 0                     | 8 of 9                               | 3 of 3     |
| `usage-aware-dispatch`             | `ratchet-workflows` | 4     | 1.00        | 0.75           | 3                     | 12 of 12                             | 4 of 4     |

<!-- /evals:groups -->

## Reading the numbers

- The gap between the two columns is the result. A high score with no gap means the model does as
  well without the skill.
- Three attempts is a small sample, and the two columns often come from different days. Read a gap
  as "the model fails this unaided", not as a precise difference.
- Each case has a priority, and with it a pass rate it must reach: critical 80%, high 70%, medium
  60%, low 50%. "Met target" counts the cases that reach theirs. At three attempts that is 3 of
  3 for critical and high and 2 of 3 for the rest, and 3 of 3 still cannot be told from a case
  that passes half the time. The priorities were proposed by an agent and are open to
  correction.
- A case has two layers. "Loaded" is how often the skill loaded, and it has its own target: 80%
  of a skill's attempts, over all its cases. A case is counted once it has a loading count
  from a run of every planned attempt; "from 1 of 9 cases" means the other eight are not
  counted yet, and the skill is not shown to meet the target until all are. "Passed" counts the attempts whose answer was right,
  whether or not the skill loaded, and is what a case's target applies to; [EVALS.md](EVALS.md)
  also gives the passes among the attempts that loaded. A skill with "n/a" under "Loaded" was
  last measured before 2026-11-26, when an attempt passed only if the skill had also loaded, so
  its "Met target" can be a loading miss. Most loading counts are three attempts of one case,
  which cannot tell 70% from 90%: read "under 80%" on three attempts as a case to rerun, and 0
  of 3 as a skill that does not load for that request.
- Each case runs in an empty sandbox with only the plugin of its skill installed, on Claude Code. The suite
  does not show how often a skill loads in a real session, or how Codex or another model does.
- Nothing is published and no hosted service is written to; cases that publish or triage are
  graded on the commands the agent attempts.

## More

- [EVALS.md](EVALS.md): every case, what it checks, and its score.
- [HISTORY.md](HISTORY.md): every run and every change to a case or grader.
- [AGENTS.md](AGENTS.md): the rules for adding and running cases.
- [ROADMAP.md](../ROADMAP.md): what is planned for the suite and the skills.

## Run it

```bash
pnpm run evals                  # every case
pnpm run evals npm-publishing   # one skill
EVAL_STOP_EARLY=1 pnpm run evals # stop each case once its verdict is settled
python3 scripts/eval-summary.py # record evals/results/latest-*.json in cases.csv
python3 scripts/eval-docs.py    # rebuild EVALS.md and the tables above from cases.csv
```

The run needs Claude Code signed in, grants the agent `Bash`, and executes each case's
`fixture.sh` on your machine, so run it only on a checkout you trust. It does not run in CI. Raw
results land in `evals/results/`, which git ignores.
