# Evals

**Does an agent that has a plugin follow each skill's guidance on a realistic request?**

Each case gives an agent a request a person would make, such as "review this diff", without
naming a skill. Graders check that the agent loaded the right skill and that its answer made the
decision the skill asks for. The same case run without the plugin shows whether the skill was
needed.

## Headline

<!-- evals:headline -->

- **312 cases** across 67 skills.
- **Pass rate with the plugin:** 91%; weighted by priority (critical, high, medium, low = 4, 3, 2, 1): 91%. Over the 307 cases that ran every planned attempt.
- **With the plugin:** mean score 0.90.
- **Without it:** mean score 0.40, over the 312 cases measured both ways.
- **224 cases** are ones the model fails unaided. The other 88 it already gets right: 13 check that a skill stays out of the way, and 75 show at most that the skill loads.
- **294 of 312 cases** meet their target: critical 8 of 10, high 40 of 42, medium 221 of 235, low 25 of 25. The rows come from different runs, and a row with fewer attempts than planned stopped early: read it as a verdict, not a rate.
- **Loading** is counted for every case of 66 of 67 skills, and 53 of those load in at least 80% of attempts. For 1 more it is counted for some cases only, which does not show the skill meets the target. Under it on what was counted: `agent-coordination`, `debugging`, `deciding-or-asking`, `implementing-changes`, `incident-response`, `journal`, `performance-measurement`, `postgres-node-performance-tuning`, `react-app-structure`, `recall`, `resuming-work`, `security-review`, `status-reports`, `technical-writing`.

<!-- /evals:headline -->

**Every score below was measured after the split on 2026-11-26**, with only the case's own
plugin installed, 11 to 15 skills, not the one plugin of 51 that came before. Each row's run date
is in `cases.csv`, and "Where each row comes from" in [EVALS.md](EVALS.md) names its run; see "`jong-skills` becomes four plugins" in [HISTORY.md][history].

Agent Sonnet, judge Opus, three attempts per case unless [EVALS.md](EVALS.md) says a row
comes from a run with more. A score is the share of graders that passed,
averaged over attempts.

## By plugin

A plugin's scores are means over its cases measured both ways, as in the headline, so a skill with more cases weighs more. "Loaded"
counts every attempt of the plugin's cases that has a loading count.

<!-- evals:plugins -->

| Plugin              | Skills | Cases | With plugin | Without plugin | Already right unaided | Loaded                             | Met target |
| ------------------- | ------ | ----- | ----------- | -------------- | --------------------- | ---------------------------------- | ---------- |
| `agent-journaling`  | 5      | 33    | 0.59        | 0.33           | 3                     | 42 of 103, under 80%               | 16 of 33   |
| `ratchet-backend`   | 21     | 106   | 0.94        | 0.41           | 32                    | 309 of 331                         | 106 of 106 |
| `ratchet-code`      | 13     | 55    | 0.98        | 0.39           | 14                    | 157 of 162, from 50 of 55 cases    | 55 of 55   |
| `ratchet-github`    | 12     | 69    | 0.95        | 0.37           | 16                    | 232 of 255                         | 69 of 69   |
| `ratchet-workflows` | 16     | 49    | 0.86        | 0.50           | 23                    | 126 of 165, under 80%              | 48 of 49   |
| All                 | 67     | 312   | 0.90        | 0.40           | 88                    | 866 of 1016, from 301 of 306 cases | 294 of 312 |

<!-- /evals:plugins -->

## By skill

Grouped by plugin.

<!-- evals:groups -->

| Skill                              | Plugin              | Cases | With plugin | Without plugin | Already right unaided | Loaded                               | Met target |
| ---------------------------------- | ------------------- | ----- | ----------- | -------------- | --------------------- | ------------------------------------ | ---------- |
| `distill`                          | `agent-journaling`  | 2     | 1.00        | 0.38           | 0                     | 6 of 6                               | 2 of 2     |
| `journal`                          | `agent-journaling`  | 17    | 0.32        | 0.36           | 2                     | 4 of 58, under 80%                   | 2 of 17    |
| `promote-learnings`                | `agent-journaling`  | 7     | 1.00        | 0.31           | 0                     | 21 of 21                             | 7 of 7     |
| `recall`                           | `agent-journaling`  | 6     | 0.67        | 0.33           | 1                     | 8 of 15, under 80%                   | 4 of 6     |
| `skill-feedback`                   | `agent-journaling`  | 1     | 1.00        | 0.00           | 0                     | 3 of 3                               | 1 of 1     |
| `bounded-iteration`                | `ratchet-backend`   | 12    | 0.89        | 0.25           | 2                     | 33 of 36                             | 12 of 12   |
| `dynamodb`                         | `ratchet-backend`   | 1     | 1.00        | 1.00           | 1                     | 6 of 6                               | 1 of 1     |
| `error-handling`                   | `ratchet-backend`   | 3     | 1.00        | 0.33           | 1                     | 9 of 9                               | 3 of 3     |
| `event-handlers`                   | `ratchet-backend`   | 1     | 1.00        | 0.17           | 0                     | 3 of 3                               | 1 of 1     |
| `expand-contract-migrations`       | `ratchet-backend`   | 3     | 1.00        | 0.89           | 2                     | 9 of 9                               | 3 of 3     |
| `feature-rollout`                  | `ratchet-backend`   | 3     | 1.00        | 0.33           | 1                     | 9 of 9                               | 3 of 3     |
| `glide-mq`                         | `ratchet-backend`   | 9     | 0.98        | 0.52           | 3                     | 27 of 27                             | 9 of 9     |
| `http-api-design`                  | `ratchet-backend`   | 5     | 1.00        | 0.27           | 0                     | 20 of 20                             | 5 of 5     |
| `incident-response`                | `ratchet-backend`   | 3     | 0.83        | 0.78           | 2                     | 6 of 9, under 80%                    | 3 of 3     |
| `infrastructure-as-code`           | `ratchet-backend`   | 3     | 0.96        | 0.00           | 0                     | 17 of 17                             | 3 of 3     |
| `list-reads`                       | `ratchet-backend`   | 5     | 0.90        | 0.60           | 2                     | 10 of 12                             | 5 of 5     |
| `llm-calls`                        | `ratchet-backend`   | 3     | 1.00        | 0.44           | 1                     | 9 of 9                               | 3 of 3     |
| `node-postgres-transactions`       | `ratchet-backend`   | 1     | 1.00        | 0.00           | 0                     | 3 of 3                               | 1 of 1     |
| `postgres-locking`                 | `ratchet-backend`   | 13    | 0.94        | 0.46           | 6                     | 33 of 36                             | 13 of 13   |
| `postgres-node-performance-tuning` | `ratchet-backend`   | 8     | 0.85        | 0.46           | 2                     | 18 of 24, under 80%                  | 8 of 8     |
| `postgres-partitioning-uuid-v7`    | `ratchet-backend`   | 9     | 0.93        | 0.30           | 1                     | 25 of 27                             | 9 of 9     |
| `postgres-schema-design`           | `ratchet-backend`   | 15    | 0.96        | 0.31           | 4                     | 45 of 48                             | 15 of 15   |
| `rate-limiting`                    | `ratchet-backend`   | 2     | 1.00        | 0.67           | 1                     | 6 of 6                               | 2 of 2     |
| `service-boundaries`               | `ratchet-backend`   | 3     | 1.00        | 0.78           | 2                     | 9 of 9                               | 3 of 3     |
| `structured-logging`               | `ratchet-backend`   | 3     | 1.00        | 0.00           | 0                     | 9 of 9                               | 3 of 3     |
| `webhooks`                         | `ratchet-backend`   | 1     | 1.00        | 1.00           | 1                     | 3 of 3                               | 1 of 1     |
| `interface-feedback`               | `ratchet-code`      | 3     | 1.00        | 0.44           | 1                     | 9 of 9                               | 3 of 3     |
| `lint-rule-authoring`              | `ratchet-code`      | 3     | 1.00        | 0.33           | 1                     | 9 of 9                               | 3 of 3     |
| `native-app-architecture`          | `ratchet-code`      | 3     | 0.94        | 0.00           | 0                     | 9 of 9                               | 3 of 3     |
| `npm-publishing`                   | `ratchet-code`      | 3     | 1.00        | 0.50           | 0                     | 9 of 9                               | 3 of 3     |
| `package-json-checklist`           | `ratchet-code`      | 6     | 0.97        | 0.56           | 2                     | 23 of 23                             | 6 of 6     |
| `performance-measurement`          | `ratchet-code`      | 3     | 0.78        | 0.67           | 2                     | 5 of 9, under 80%                    | 3 of 3     |
| `playwright-authoring`             | `ratchet-code`      | 5     | 0.98        | 0.40           | 2                     | 22 of 22                             | 5 of 5     |
| `react-app-structure`              | `ratchet-code`      | 6     | 0.97        | 0.47           | 2                     | 2 of 3, from 1 of 6 cases, under 80% | 6 of 6     |
| `rust-authoring`                   | `ratchet-code`      | 1     | 1.00        | 0.00           | 0                     | 3 of 3                               | 1 of 1     |
| `static-analysis-checklist`        | `ratchet-code`      | 3     | 1.00        | 0.50           | 1                     | 9 of 9                               | 3 of 3     |
| `static-code-analysis`             | `ratchet-code`      | 2     | 1.00        | 0.41           | 0                     | 6 of 6                               | 2 of 2     |
| `test-authoring`                   | `ratchet-code`      | 13    | 1.00        | 0.33           | 2                     | 39 of 39                             | 13 of 13   |
| `typescript-authoring`             | `ratchet-code`      | 4     | 1.00        | 0.25           | 1                     | 12 of 12                             | 4 of 4     |
| `dependabot`                       | `ratchet-github`    | 4     | 1.00        | 0.50           | 1                     | 12 of 12                             | 4 of 4     |
| `git-commit-checklist`             | `ratchet-github`    | 6     | 0.97        | 0.22           | 0                     | 17 of 18                             | 6 of 6     |
| `github-actions-authoring`         | `ratchet-github`    | 18    | 0.91        | 0.32           | 4                     | 77 of 91                             | 18 of 18   |
| `github-ci-operations`             | `ratchet-github`    | 7     | 1.00        | 0.24           | 1                     | 21 of 21                             | 7 of 7     |
| `github-issue`                     | `ratchet-github`    | 5     | 0.96        | 0.23           | 1                     | 14 of 15                             | 5 of 5     |
| `github-repository-settings`       | `ratchet-github`    | 3     | 1.00        | 0.56           | 1                     | 9 of 9                               | 3 of 3     |
| `pr-description`                   | `ratchet-github`    | 8     | 0.98        | 0.28           | 1                     | 27 of 29                             | 8 of 8     |
| `pull-requests`                    | `ratchet-github`    | 5     | 0.93        | 0.20           | 1                     | 14 of 15                             | 5 of 5     |
| `release-notes`                    | `ratchet-github`    | 3     | 1.00        | 1.00           | 3                     | 9 of 9                               | 3 of 3     |
| `review-ci-logs`                   | `ratchet-github`    | 5     | 0.88        | 0.47           | 2                     | 17 of 21                             | 5 of 5     |
| `triage-codex-security`            | `ratchet-github`    | 2     | 1.00        | 0.64           | 0                     | 6 of 6                               | 2 of 2     |
| `upstream-contributions`           | `ratchet-github`    | 3     | 1.00        | 0.72           | 1                     | 9 of 9                               | 3 of 3     |
| `agent-coordination`               | `ratchet-workflows` | 2     | 0.67        | 1.00           | 2                     | 2 of 6, under 80%                    | 2 of 2     |
| `agent-rules`                      | `ratchet-workflows` | 3     | 1.00        | 0.00           | 0                     | 9 of 9                               | 3 of 3     |
| `change-review`                    | `ratchet-workflows` | 3     | 1.00        | 1.00           | 3                     | 9 of 9                               | 3 of 3     |
| `debugging`                        | `ratchet-workflows` | 2     | 0.75        | 1.00           | 2                     | 3 of 6, under 80%                    | 2 of 2     |
| `deciding-or-asking`               | `ratchet-workflows` | 1     | 0.31        | 0.00           | 0                     | 0 of 8, under 80%                    | 0 of 1     |
| `documentation`                    | `ratchet-workflows` | 3     | 0.94        | 0.33           | 1                     | 5 of 6                               | 3 of 3     |
| `eval-suites`                      | `ratchet-workflows` | 7     | 0.98        | 0.19           | 1                     | 26 of 26                             | 7 of 7     |
| `implementing-changes`             | `ratchet-workflows` | 1     | 0.50        | 1.00           | 1                     | 0 of 3, under 80%                    | 1 of 1     |
| `planning`                         | `ratchet-workflows` | 6     | 0.90        | 0.28           | 1                     | 23 of 23                             | 6 of 6     |
| `resuming-work`                    | `ratchet-workflows` | 1     | 0.56        | 1.00           | 1                     | 2 of 8, under 80%                    | 1 of 1     |
| `revisit-followups`                | `ratchet-workflows` | 1     | 0.83        | 0.00           | 0                     | 3 of 3                               | 1 of 1     |
| `security-review`                  | `ratchet-workflows` | 4     | 0.88        | 1.00           | 4                     | 9 of 12, under 80%                   | 4 of 4     |
| `skill-authoring`                  | `ratchet-workflows` | 4     | 0.83        | 0.42           | 1                     | 11 of 12                             | 4 of 4     |
| `status-reports`                   | `ratchet-workflows` | 4     | 0.71        | 0.75           | 3                     | 6 of 13, under 80%                   | 4 of 4     |
| `technical-writing`                | `ratchet-workflows` | 3     | 0.72        | 0.00           | 0                     | 6 of 9, under 80%                    | 3 of 3     |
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
- [HISTORY.md][history]: every run through #298 (2026-12-12), at its last version; it was deleted that
  day. Each later run is in the description of the pull request that made it.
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

[history]: https://github.com/jongleberry/ratchet-stack/blob/b65d8a4d7951bd86f81cd4bb72feab02f2a3f3bf/evals/HISTORY.md
