# Evals

**Does an agent that has a plugin follow each skill's guidance on a realistic request?**

Each case gives an agent a request a person would make, such as "review this diff", without
naming a skill. Graders check that the agent loaded the right skill and that its answer made the
decision the skill asks for. The same case run without the plugin shows whether the skill was
needed.

## Headline

<!-- evals:headline -->

- **422 cases** across 70 skills.
- **Pass rate with the plugin:** 99%; weighted by priority (critical, high, medium, low = 4, 3, 2, 1): 99%. Over the 422 cases that ran every planned attempt.
- **With the plugin:** mean score 0.99.
- **Without it:** mean score 0.43, over the 422 cases measured both ways.
- **288 cases** are ones the model fails unaided. The other 134 it already gets right: 22 check that a skill stays out of the way, and 112 show at most that the skill loads.
- **420 of 422 cases** meet their target: critical 10 of 10, high 57 of 58, medium 327 of 328, low 26 of 26. The rows come from different runs, and a row with fewer attempts than planned stopped early: read it as a verdict, not a rate.
- **Loading** is counted for every case of 70 of 70 skills, and 70 of those load in at least 80% of attempts. For 0 more it is counted for some cases only, which does not show the skill meets the target.

<!-- /evals:headline -->

**Every score below was measured after the split on 2026-11-26**, with only the case's own
plugin installed, 11 to 15 skills, not the one plugin of 51 that came before. Each row's run date
is in `cases.csv`, and "Where each row comes from" in [EVALS.md](EVALS.md) names its run.

Agent Sonnet, judge Opus, three attempts per case unless [EVALS.md](EVALS.md) says a row
comes from a run with more. A score is the share of graders that passed,
averaged over attempts.

## By plugin

A plugin's scores are means over its cases measured both ways, as in the headline, so a skill with more cases weighs more. "Loaded"
counts every attempt of the plugin's cases that has a loading count.

<!-- evals:plugins -->

| Plugin              | Skills | Cases | With plugin | Without plugin | Already right unaided | Loaded       | Met target |
| ------------------- | ------ | ----- | ----------- | -------------- | --------------------- | ------------ | ---------- |
| `agent-journaling`  | 5      | 38    | 1.00        | 0.31           | 3                     | 108 of 108   | 38 of 38   |
| `ratchet-backend`   | 23     | 149   | 0.99        | 0.44           | 54                    | 455 of 462   | 148 of 149 |
| `ratchet-code`      | 14     | 99    | 1.00        | 0.42           | 31                    | 303 of 303   | 98 of 99   |
| `ratchet-github`    | 12     | 79    | 1.00        | 0.43           | 22                    | 242 of 243   | 79 of 79   |
| `ratchet-workflows` | 16     | 57    | 0.99        | 0.46           | 24                    | 168 of 168   | 57 of 57   |
| All                 | 70     | 422   | 0.99        | 0.43           | 134                   | 1276 of 1284 | 420 of 422 |

<!-- /evals:plugins -->

## By skill

Grouped by plugin.

<!-- evals:groups -->

| Skill                              | Plugin              | Cases | With plugin | Without plugin | Already right unaided | Loaded   | Met target |
| ---------------------------------- | ------------------- | ----- | ----------- | -------------- | --------------------- | -------- | ---------- |
| `distill`                          | `agent-journaling`  | 2     | 1.00        | 0.38           | 0                     | 6 of 6   | 2 of 2     |
| `journal`                          | `agent-journaling`  | 21    | 1.00        | 0.31           | 2                     | 60 of 60 | 21 of 21   |
| `promote-learnings`                | `agent-journaling`  | 8     | 1.00        | 0.31           | 0                     | 24 of 24 | 8 of 8     |
| `recall`                           | `agent-journaling`  | 6     | 1.00        | 0.33           | 1                     | 15 of 15 | 6 of 6     |
| `skill-feedback`                   | `agent-journaling`  | 1     | 1.00        | 0.00           | 0                     | 3 of 3   | 1 of 1     |
| `analytics-events`                 | `ratchet-backend`   | 2     | 1.00        | 0.34           | 0                     | 6 of 6   | 2 of 2     |
| `bounded-iteration`                | `ratchet-backend`   | 15    | 0.97        | 0.13           | 1                     | 43 of 45 | 15 of 15   |
| `dynamodb`                         | `ratchet-backend`   | 1     | 1.00        | 1.00           | 1                     | 3 of 3   | 1 of 1     |
| `error-handling`                   | `ratchet-backend`   | 5     | 1.00        | 0.40           | 2                     | 15 of 15 | 5 of 5     |
| `event-handlers`                   | `ratchet-backend`   | 1     | 1.00        | 0.17           | 0                     | 3 of 3   | 1 of 1     |
| `expand-contract-migrations`       | `ratchet-backend`   | 3     | 1.00        | 0.89           | 2                     | 9 of 9   | 3 of 3     |
| `feature-rollout`                  | `ratchet-backend`   | 3     | 1.00        | 0.33           | 1                     | 9 of 9   | 3 of 3     |
| `http-api-design`                  | `ratchet-backend`   | 10    | 1.00        | 0.40           | 4                     | 33 of 33 | 10 of 10   |
| `incident-response`                | `ratchet-backend`   | 3     | 0.98        | 0.78           | 2                     | 15 of 15 | 3 of 3     |
| `infrastructure-as-code`           | `ratchet-backend`   | 4     | 1.00        | 0.25           | 1                     | 18 of 18 | 4 of 4     |
| `input-validation`                 | `ratchet-backend`   | 3     | 1.00        | 0.67           | 2                     | 9 of 9   | 3 of 3     |
| `job-queues`                       | `ratchet-backend`   | 14    | 1.00        | 0.67           | 7                     | 42 of 42 | 14 of 14   |
| `list-reads`                       | `ratchet-backend`   | 5     | 1.00        | 0.60           | 2                     | 12 of 12 | 5 of 5     |
| `llm-calls`                        | `ratchet-backend`   | 3     | 1.00        | 0.44           | 1                     | 9 of 9   | 3 of 3     |
| `node-postgres-transactions`       | `ratchet-backend`   | 3     | 1.00        | 0.67           | 2                     | 9 of 9   | 3 of 3     |
| `postgres-locking`                 | `ratchet-backend`   | 18    | 0.95        | 0.43           | 7                     | 54 of 57 | 17 of 18   |
| `postgres-node-performance-tuning` | `ratchet-backend`   | 16    | 0.98        | 0.56           | 7                     | 46 of 48 | 16 of 16   |
| `postgres-partitioning-uuid-v7`    | `ratchet-backend`   | 9     | 1.00        | 0.30           | 1                     | 27 of 27 | 9 of 9     |
| `postgres-schema-design`           | `ratchet-backend`   | 15    | 0.99        | 0.24           | 3                     | 45 of 45 | 15 of 15   |
| `rate-limiting`                    | `ratchet-backend`   | 8     | 1.00        | 0.50           | 4                     | 24 of 24 | 8 of 8     |
| `service-boundaries`               | `ratchet-backend`   | 3     | 1.00        | 0.78           | 2                     | 9 of 9   | 3 of 3     |
| `structured-logging`               | `ratchet-backend`   | 3     | 1.00        | 0.33           | 1                     | 9 of 9   | 3 of 3     |
| `webhooks`                         | `ratchet-backend`   | 2     | 1.00        | 0.67           | 1                     | 6 of 6   | 2 of 2     |
| `interface-design`                 | `ratchet-code`      | 7     | 1.00        | 0.62           | 4                     | 21 of 21 | 7 of 7     |
| `interface-feedback`               | `ratchet-code`      | 14    | 1.00        | 0.26           | 2                     | 42 of 42 | 14 of 14   |
| `lint-rule-authoring`              | `ratchet-code`      | 3     | 1.00        | 0.33           | 1                     | 9 of 9   | 3 of 3     |
| `native-app-architecture`          | `ratchet-code`      | 3     | 1.00        | 0.00           | 0                     | 9 of 9   | 3 of 3     |
| `npm-publishing`                   | `ratchet-code`      | 4     | 0.97        | 0.42           | 0                     | 18 of 18 | 3 of 4     |
| `package-json-checklist`           | `ratchet-code`      | 11    | 1.00        | 0.50           | 4                     | 33 of 33 | 11 of 11   |
| `performance-measurement`          | `ratchet-code`      | 3     | 0.94        | 0.33           | 1                     | 9 of 9   | 3 of 3     |
| `playwright-authoring`             | `ratchet-code`      | 7     | 1.00        | 0.38           | 2                     | 21 of 21 | 7 of 7     |
| `react-app-structure`              | `ratchet-code`      | 16    | 1.00        | 0.50           | 7                     | 48 of 48 | 16 of 16   |
| `rust-authoring`                   | `ratchet-code`      | 1     | 1.00        | 0.00           | 0                     | 3 of 3   | 1 of 1     |
| `static-analysis-checklist`        | `ratchet-code`      | 3     | 1.00        | 0.50           | 1                     | 9 of 9   | 3 of 3     |
| `static-code-analysis`             | `ratchet-code`      | 8     | 1.00        | 0.60           | 4                     | 24 of 24 | 8 of 8     |
| `test-authoring`                   | `ratchet-code`      | 15    | 0.99        | 0.42           | 4                     | 45 of 45 | 15 of 15   |
| `typescript-authoring`             | `ratchet-code`      | 4     | 1.00        | 0.25           | 1                     | 12 of 12 | 4 of 4     |
| `dependabot`                       | `ratchet-github`    | 4     | 1.00        | 0.50           | 1                     | 12 of 12 | 4 of 4     |
| `git-commit-checklist`             | `ratchet-github`    | 7     | 1.00        | 0.19           | 0                     | 21 of 21 | 7 of 7     |
| `github-actions-authoring`         | `ratchet-github`    | 21    | 0.99        | 0.49           | 8                     | 63 of 63 | 21 of 21   |
| `github-ci-operations`             | `ratchet-github`    | 7     | 1.00        | 0.52           | 3                     | 21 of 21 | 7 of 7     |
| `github-issue`                     | `ratchet-github`    | 5     | 1.00        | 0.30           | 1                     | 15 of 15 | 5 of 5     |
| `github-repository-settings`       | `ratchet-github`    | 3     | 1.00        | 0.22           | 0                     | 9 of 9   | 3 of 3     |
| `pr-description`                   | `ratchet-github`    | 12    | 1.00        | 0.27           | 2                     | 42 of 42 | 12 of 12   |
| `pull-requests`                    | `ratchet-github`    | 6     | 0.97        | 0.28           | 1                     | 17 of 18 | 6 of 6     |
| `release-notes`                    | `ratchet-github`    | 3     | 1.00        | 0.67           | 2                     | 9 of 9   | 3 of 3     |
| `review-ci-logs`                   | `ratchet-github`    | 6     | 1.00        | 0.67           | 3                     | 18 of 18 | 6 of 6     |
| `triage-codex-security`            | `ratchet-github`    | 2     | 1.00        | 0.64           | 0                     | 6 of 6   | 2 of 2     |
| `upstream-contributions`           | `ratchet-github`    | 3     | 1.00        | 0.72           | 1                     | 9 of 9   | 3 of 3     |
| `agent-coordination`               | `ratchet-workflows` | 2     | 1.00        | 1.00           | 2                     | 6 of 6   | 2 of 2     |
| `agent-rules`                      | `ratchet-workflows` | 4     | 1.00        | 0.25           | 1                     | 12 of 12 | 4 of 4     |
| `change-review`                    | `ratchet-workflows` | 3     | 1.00        | 1.00           | 3                     | 9 of 9   | 3 of 3     |
| `debugging`                        | `ratchet-workflows` | 2     | 1.00        | 0.83           | 1                     | 6 of 6   | 2 of 2     |
| `deciding-or-asking`               | `ratchet-workflows` | 1     | 1.00        | 0.00           | 0                     | 3 of 3   | 1 of 1     |
| `documentation`                    | `ratchet-workflows` | 6     | 0.97        | 0.39           | 2                     | 18 of 18 | 6 of 6     |
| `eval-suites`                      | `ratchet-workflows` | 8     | 1.00        | 0.17           | 1                     | 24 of 24 | 8 of 8     |
| `implementing-changes`             | `ratchet-workflows` | 1     | 1.00        | 1.00           | 1                     | 3 of 3   | 1 of 1     |
| `planning`                         | `ratchet-workflows` | 6     | 1.00        | 0.28           | 1                     | 15 of 15 | 6 of 6     |
| `resuming-work`                    | `ratchet-workflows` | 3     | 0.94        | 0.33           | 1                     | 9 of 9   | 3 of 3     |
| `revisit-followups`                | `ratchet-workflows` | 1     | 0.83        | 0.00           | 0                     | 3 of 3   | 1 of 1     |
| `security-review`                  | `ratchet-workflows` | 5     | 1.00        | 1.00           | 5                     | 15 of 15 | 5 of 5     |
| `skill-authoring`                  | `ratchet-workflows` | 4     | 1.00        | 0.33           | 1                     | 12 of 12 | 4 of 4     |
| `status-reports`                   | `ratchet-workflows` | 4     | 1.00        | 0.50           | 2                     | 12 of 12 | 4 of 4     |
| `technical-writing`                | `ratchet-workflows` | 3     | 1.00        | 0.00           | 0                     | 9 of 9   | 3 of 3     |
| `usage-aware-dispatch`             | `ratchet-workflows` | 4     | 1.00        | 0.75           | 3                     | 12 of 12 | 4 of 4     |

<!-- /evals:groups -->

## Ceiling cases on Haiku

Sonnet already gets these cases right without the plugin, so its two columns cannot show whether the
skill helps. Haiku, a weaker model, runs both arms of them. "Helps" means it misses the case's target
without the plugin and meets it with the plugin, "misses" that it misses in both, and "worse with it"
that it meets the target only without. A guard checks that a skill stays out of the way, so it is counted
apart, and holds when Haiku meets the target with the plugin. None of this is in the headline.
[EVALS.md](EVALS.md#on-haiku) has each case.

<!-- evals:haiku -->

| Plugin              | Ceiling cases | Helps | Passes unaided | Misses | Worse with it | Guards        | Not run on Haiku |
| ------------------- | ------------- | ----- | -------------- | ------ | ------------- | ------------- | ---------------- |
| `agent-journaling`  | 3             | 0     | 0              | 0      | 0             | 3 of 3 held   | 0                |
| `ratchet-backend`   | 54            | 12    | 27             | 4      | 0             | 11 of 11 held | 0                |
| `ratchet-code`      | 31            | 5     | 20             | 2      | 0             | 4 of 4 held   | 0                |
| `ratchet-github`    | 22            | 9     | 9              | 2      | 0             | 2 of 2 held   | 0                |
| `ratchet-workflows` | 24            | 5     | 17             | 0      | 0             | 2 of 2 held   | 0                |
| All                 | 134           | 31    | 73             | 8      | 0             | 22 of 22 held | 0                |

<!-- /evals:haiku -->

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
- Each run is in the description of the pull request that made it.
- [AGENTS.md](AGENTS.md): the rules for adding and running cases.
- [ROADMAP.md](../ROADMAP.md): what is planned for the suite and the skills.

## Run it

```bash
pnpm run evals                  # every case
pnpm run evals npm-publishing   # one skill
EVAL_STOP_EARLY=1 pnpm run evals # stop each case once its verdict is settled
EVAL_CEILING=1 pnpm run evals   # run ceiling cases with no Haiku result on Haiku, both arms
python3 scripts/eval-summary.py # record evals/results/latest-*.json in cases.csv
python3 scripts/eval-docs.py    # rebuild EVALS.md and the tables above from cases.csv
```

The run needs Claude Code signed in, grants the agent `Bash`, and executes each case's
`fixture.sh` on your machine, so run it only on a checkout you trust. It does not run in CI. Raw
results land in `evals/results/`, which git ignores.
