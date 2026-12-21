# Ratchet stack

The `ratchet-stack` marketplace of agent plugins for Claude Code and Codex. Add the marketplace
once, then install any plugin from it.

[How Ratchet Stack works](docs/README.md) covers model cost, verification, autonomous delivery and shared learning.

## Plugins

| Plugin                                                                                              | Type                                 | What it does                                                                                                                                                                                                  |
| --------------------------------------------------------------------------------------------------- | ------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [ratchet-workflows](plugins/ratchet-workflows)                                                      | Skills                               | How an agent works on a task: planning, deciding or asking, debugging, review, status, docs, and evals.                                                                                                       |
| [ratchet-github](plugins/ratchet-github)                                                            | Skills                               | Git and GitHub work: commits, pull requests, issues, Actions, CI, Dependabot, and repository settings.                                                                                                        |
| [ratchet-backend](plugins/ratchet-backend)                                                          | Skills                               | Backend design: PostgreSQL, DynamoDB, migrations, lists and loops, queues, HTTP APIs, webhooks, errors, and logging.                                                                                          |
| [ratchet-code](plugins/ratchet-code)                                                                | Skills                               | Writing code and its checks: TypeScript, Rust, React and native apps, tests, packages, and static analysis.                                                                                                   |
| [agent-journaling](plugins/agent-journaling)                                                        | Skills                               | Records and reuses what agents learn from friction: recalls saved learnings before work, journals friction to `agent-blackboard`, saves verified gotchas to `agent-learnings`, and promotes or distills them. |
| [supervisor](https://github.com/jongleberry/supervisor)                                             | Skills + CLI + MCP server            | Supervises coding agents across GitHub repositories: routes work to each repository's owner, takes the work no one owns, unblocks stuck agents, and records every merge it makes.                             |
| [no-mistakes](https://github.com/jongleberry/no-mistakes)                                           | Skill + CLI                          | Deterministic checks for agents and CI: which files, tests, and routes a change reaches, the test plan to run, and static checks that keep those answers true. No model, no running app.                      |
| [no-mistakes-rules](https://github.com/jongleberry/no-mistakes/tree/main/plugins/no-mistakes-rules) | Skills                               | MUST NOT / SHOULD NOT rules, per area, for the mistakes no check can catch; `no-mistakes` checks against them.                                                                                                |
| [pr-shepherd](https://github.com/jongleberry/pr-shepherd)                                           | Skills + hooks + CLI                 | Takes a pull request through CI, review comments, and merge.                                                                                                                                                  |
| [code-reviewer](https://github.com/jongleberry/code-reviewer)                                       | Skills + CLI                         | Standing multi-pillar code reviewer with label intake and follow-up reviews.                                                                                                                                  |
| [hook-harness](https://github.com/jongleberry/hook-harness)                                         | Skill + CLI + MCP server + AWS relay | Delivers GitHub events to a waiting agent: failed CI, merge-queue ejections, reviews, and slash commands. Events are buffered for a day, so an agent that restarts or hits a usage limit misses none.         |
| [agent-blackboard](https://github.com/jongleberry/agent-blackboard)                                 | Skills + MCP server + service        | Records what agents do, session by session, so a later agent can review it and turn it into fixes.                                                                                                            |
| [agent-learnings](https://github.com/jongleberry/agent-learnings)                                   | MCP server + CLI + service           | Saves the gotchas agents hit, scoped by repository path and branch, so the next agent finds them before it hits them.                                                                                         |
| [service-status](https://github.com/jongleberry/service-status)                                     | Skill + hooks                        | Tells an agent when a failure is a third-party outage and not its bug.                                                                                                                                        |
| [skill-induction](https://github.com/jongleberry/skill-induction)                                   | Skill + CLI                          | Finds recurring retries, failures, and token waste in local agent transcripts, and turns them into a short list of changes worth making.                                                                      |

The four `ratchet-*` plugins and `agent-journaling` are skills that live in this repository; their
skills are listed [below](#skills). `agent-journaling` needs the `agent-blackboard` or
`agent-learnings` tools, or both. Each other plugin lives in its own repository, and the marketplace points
at it.

## Install

Claude Code:

```bash
claude plugin marketplace add jongleberry/ratchet-stack
claude plugin install ratchet-workflows@ratchet-stack
claude plugin install pr-shepherd@ratchet-stack
```

Codex:

```bash
codex plugin marketplace add jongleberry/ratchet-stack --ref main
codex plugin add ratchet-workflows@ratchet-stack
codex plugin add pr-shepherd@ratchet-stack
```

A plugin whose manifest sets no `version`, such as the `ratchet-*` plugins, has no releases to track: Claude
Code treats each commit on its `main` as an update. A plugin whose manifest sets a `version`
updates only when its repository releases a new version. Codex picks up changes when you run
`codex plugin marketplace upgrade ratchet-stack`.

## Skills

Generic agent skills that explain a design or a procedure. A skill may say which approach to pick
and why. It holds no organization-specific policy; a consuming repository adds its own rules on
top, in its `AGENTS.md`. Install only the plugins whose work you do: an agent keeps the description
of every installed skill in context. A skill loads as `<plugin>:<skill>`, for example
`ratchet-github:dependabot`.

### ratchet-workflows

How an agent works on a task: planning, deciding or asking, debugging, review, status, docs, and evals.

| Skill                                                                                    | Use it when                                                                          |
| ---------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| [`agent-coordination`](plugins/ratchet-workflows/skills/agent-coordination/SKILL.md)     | Delegating to workers and handling messages from other agents.                       |
| [`agent-rules`](plugins/ratchet-workflows/skills/agent-rules/SKILL.md)                   | Deciding what goes in `AGENTS.md`, a skill, docs, or a check.                        |
| [`change-review`](plugins/ratchet-workflows/skills/change-review/SKILL.md)               | Reviewing a change and verifying a finding before acting on it.                      |
| [`debugging`](plugins/ratchet-workflows/skills/debugging/SKILL.md)                       | Finding the cause of a failure before changing code.                                 |
| [`deciding-or-asking`](plugins/ratchet-workflows/skills/deciding-or-asking/SKILL.md)     | Taking a settled choice without asking, and asking only about what cannot be undone. |
| [`documentation`](plugins/ratchet-workflows/skills/documentation/SKILL.md)               | Deciding what goes in docs and code comments.                                        |
| [`eval-suites`](plugins/ratchet-workflows/skills/eval-suites/SKILL.md)                   | Choosing kinds of eval, documenting scores and rules, and recording each run.        |
| [`implementing-changes`](plugins/ratchet-workflows/skills/implementing-changes/SKILL.md) | Fixing or building a change, and the checks before handing it off.                   |
| [`planning`](plugins/ratchet-workflows/skills/planning/SKILL.md)                         | Planning a non-trivial change: impact, verification, a handoff plan.                 |
| [`resuming-work`](plugins/ratchet-workflows/skills/resuming-work/SKILL.md)               | Picking up work after an interruption, and leaving it resumable.                     |
| [`revisit-followups`](plugins/ratchet-workflows/skills/revisit-followups/SKILL.md)       | Sweeping merged work for deferred follow-ups that are still needed.                  |
| [`security-review`](plugins/ratchet-workflows/skills/security-review/SKILL.md)           | Reviewing a change for security: what an attacker controls, authorization, findings. |
| [`skill-authoring`](plugins/ratchet-workflows/skills/skill-authoring/SKILL.md)           | Writing a skill: description, body, references, splitting, and evals.                |
| [`status-reports`](plugins/ratchet-workflows/skills/status-reports/SKILL.md)             | Writing a status or handoff note: checked claims, who is affected, who decided.      |
| [`technical-writing`](plugins/ratchet-workflows/skills/technical-writing/SKILL.md)       | Structuring a document for scanning: summary first, audiences, facts, terms.         |
| [`usage-aware-dispatch`](plugins/ratchet-workflows/skills/usage-aware-dispatch/SKILL.md) | Choosing which subscription account or model runs an agent task.                     |

### ratchet-github

Git and GitHub work: commits, pull requests, issues, Actions, CI, Dependabot, and repository settings.

| Skill                                                                                             | Use it when                                                                                                              |
| ------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| [`dependabot`](plugins/ratchet-github/skills/dependabot/SKILL.md)                                 | Configuring Dependabot coverage, grouping, cooldowns, secrets, and runs.                                                 |
| [`git-commit-checklist`](plugins/ratchet-github/skills/git-commit-checklist/SKILL.md)             | Committing, and rebasing or force-pushing a branch others also push to.                                                  |
| [`github-actions-authoring`](plugins/ratchet-github/skills/github-actions-authoring/SKILL.md)     | Writing workflows: events not polling, triggers, timeouts, runners, pins, job size.                                      |
| [`github-ci-operations`](plugins/ratchet-github/skills/github-ci-operations/SKILL.md)             | CI that is slow, queued, or costly: measuring, runner limits, a backlog, which runs to cancel, with tested scripts.      |
| [`github-issue`](plugins/ratchet-github/skills/github-issue/SKILL.md)                             | Filing, organizing, labeling, closing, and linking GitHub issues, with a high bar for new labels.                        |
| [`github-repository-settings`](plugins/ratchet-github/skills/github-repository-settings/SKILL.md) | Limiting pull requests to collaborators, gating outside contributors' CI, and auditing labels, milestones, and projects. |
| [`pr-description`](plugins/ratchet-github/skills/pr-description/SKILL.md)                         | Writing a pull request description: problem, change, impact, before/after.                                               |
| [`pull-requests`](plugins/ratchet-github/skills/pull-requests/SKILL.md)                           | Scoping, stacking, answering review on, finishing, and merging pull requests.                                            |
| [`release-notes`](plugins/ratchet-github/skills/release-notes/SKILL.md)                           | Writing release notes and a changelog, and choosing the version number.                                                  |
| [`review-ci-logs`](plugins/ratchet-github/skills/review-ci-logs/SKILL.md)                         | Diagnosing a CI failure or noisy CI output from the logs.                                                                |
| [`triage-codex-security`](plugins/ratchet-github/skills/triage-codex-security/SKILL.md)           | Triaging Codex Security findings into explicitly approved actions.                                                       |
| [`upstream-contributions`](plugins/ratchet-github/skills/upstream-contributions/SKILL.md)         | Contributing to a repository you do not own: its rules first, its templates, and a pull request in the fork too.         |

### ratchet-backend

Backend design: PostgreSQL, migrations, lists and loops, queues, HTTP APIs, webhooks, errors, and logging.

| Skill                                                                                                          | Use it when                                                                                                               |
| -------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| [`analytics-events`](plugins/ratchet-backend/skills/analytics-events/SKILL.md)                                 | Recording analytics events and metrics: telemetry that only observes, one batched events route, a feature's own copy.     |
| [`bounded-iteration`](plugins/ratchet-backend/skills/bounded-iteration/SKILL.md)                               | Writing a sweep, backfill, dispatcher, or export that must stay bounded.                                                  |
| [`dynamodb`](plugins/ratchet-backend/skills/dynamodb/SKILL.md)                                                 | DynamoDB keys from access patterns, bounded reads, conditional writes, and batch retries.                                 |
| [`error-handling`](plugins/ratchet-backend/skills/error-handling/SKILL.md)                                     | Throwing, matching, and reporting errors: codes, attributes, and a tracker.                                               |
| [`event-handlers`](plugins/ratchet-backend/skills/event-handlers/SKILL.md)                                     | Code that acts on an event: no fixed delays, de-duplicating by current state, deferring without losing work.              |
| [`expand-contract-migrations`](plugins/ratchet-backend/skills/expand-contract-migrations/SKILL.md)             | Renaming or dropping a column, table, or field without a deploy-time break.                                               |
| [`feature-rollout`](plugins/ratchet-backend/skills/feature-rollout/SKILL.md)                                   | Adding a feature flag, or a table or service that needs an entry point.                                                   |
| [`http-api-design`](plugins/ratchet-backend/skills/http-api-design/SKILL.md)                                   | Shaping an HTTP API: resources, thin handlers, identifiers, secrets.                                                      |
| [`incident-response`](plugins/ratchet-backend/skills/incident-response/SKILL.md)                               | Responding to a production incident: mitigate first, timeline, status updates.                                            |
| [`infrastructure-as-code`](plugins/ratchet-backend/skills/infrastructure-as-code/SKILL.md)                     | Writing OpenTofu, IAM policies, and deploy or recovery code that reads infrastructure.                                    |
| [`input-validation`](plugins/ratchet-backend/skills/input-validation/SKILL.md)                                 | Writing a request schema, form, or text helper: one owner for each limit, tests at the limit.                             |
| [`job-queues`](plugins/ratchet-backend/skills/job-queues/SKILL.md)                                             | Designing job queues (glide-mq, BullMQ): when to add a queue, lanes, concurrency, rate limits, and leases.                |
| [`list-reads`](plugins/ratchet-backend/skills/list-reads/SKILL.md)                                             | Writing a list endpoint, feed, or paginated query.                                                                        |
| [`llm-calls`](plugins/ratchet-backend/skills/llm-calls/SKILL.md)                                               | Calling a language model: one call per decision, untrusted content in prompts, tools.                                     |
| [`node-postgres-transactions`](plugins/ratchet-backend/skills/node-postgres-transactions/SKILL.md)             | Opening, joining, or ending a transaction through node-postgres, and probing whether one is open.                         |
| [`postgres-locking`](plugins/ratchet-backend/skills/postgres-locking/SKILL.md)                                 | When PostgreSQL code may take a lock, and what to use instead.                                                            |
| [`postgres-node-performance-tuning`](plugins/ratchet-backend/skills/postgres-node-performance-tuning/SKILL.md) | Writing or tuning a query: shape, indexes, plans, round trips.                                                            |
| [`postgres-partitioning-uuid-v7`](plugins/ratchet-backend/skills/postgres-partitioning-uuid-v7/SKILL.md)       | Partitioning and pruning a table keyed by UUIDv7.                                                                         |
| [`postgres-schema-design`](plugins/ratchet-backend/skills/postgres-schema-design/SKILL.md)                     | Designing tables, relations, history, and retention, simplest design first.                                               |
| [`rate-limiting`](plugins/ratchet-backend/skills/rate-limiting/SKILL.md)                                       | Adding or reviewing a rate limit: algorithm, key, atomic windows on a cluster, failing open or closed, 429s, and beacons. |
| [`service-boundaries`](plugins/ratchet-backend/skills/service-boundaries/SKILL.md)                             | Calling another service or a partner API, or handling a webhook.                                                          |
| [`structured-logging`](plugins/ratchet-backend/skills/structured-logging/SKILL.md)                             | Writing log lines with a static message and structured fields.                                                            |
| [`webhooks`](plugins/ratchet-backend/skills/webhooks/SKILL.md)                                                 | Receiving or sending webhooks: signatures, replay, duplicates, order, retries, customer URLs, hosted-flow returns.        |

### ratchet-code

Writing code and its checks: TypeScript, Rust, React and native apps, tests, packages, and static analysis.

| Skill                                                                                         | Use it when                                                                               |
| --------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| [`interface-feedback`](plugins/ratchet-code/skills/interface-feedback/SKILL.md)               | Showing actions, errors, and submit results to a user.                                    |
| [`lint-rule-authoring`](plugins/ratchet-code/skills/lint-rule-authoring/SKILL.md)             | Writing the code of a lint rule or AST check: bindings, untraceable names, fixtures.      |
| [`native-app-architecture`](plugins/ratchet-code/skills/native-app-architecture/SKILL.md)     | Structuring a native app around a portable core with thin views.                          |
| [`npm-publishing`](plugins/ratchet-code/skills/npm-publishing/SKILL.md)                       | A first npm publish, trusted publishing, and a release workflow that bumps and publishes. |
| [`package-json-checklist`](plugins/ratchet-code/skills/package-json-checklist/SKILL.md)       | Changing `package.json`, a lockfile, or a package entry point.                            |
| [`performance-measurement`](plugins/ratchet-code/skills/performance-measurement/SKILL.md)     | Measuring performance: baselines, profiles, benchmarks, and claims beyond the noise.      |
| [`playwright-authoring`](plugins/ratchet-code/skills/playwright-authoring/SKILL.md)           | Writing browser tests: what needs a browser, locators, and test ids.                      |
| [`react-app-structure`](plugins/ratchet-code/skills/react-app-structure/SKILL.md)             | Structuring API calls, links, redirects, and config in a React app.                       |
| [`rust-authoring`](plugins/ratchet-code/skills/rust-authoring/SKILL.md)                       | Laying out Rust tests and caches, and running heavy cargo builds.                         |
| [`static-analysis-checklist`](plugins/ratchet-code/skills/static-analysis-checklist/SKILL.md) | Adding or changing one static-analysis invariant.                                         |
| [`static-code-analysis`](plugins/ratchet-code/skills/static-code-analysis/SKILL.md)           | Creating a repository: which static checks to add and how strict to start.                |
| [`test-authoring`](plugins/ratchet-code/skills/test-authoring/SKILL.md)                       | Which tests to write; fixtures, mocks, guards; Vitest, Storybook, Swift, .NET.            |
| [`typescript-authoring`](plugins/ratchet-code/skills/typescript-authoring/SKILL.md)           | Writing TypeScript without aliases, shims, or hidden calls.                               |

### agent-journaling

Recording and reusing what agents learn from friction, through `agent-blackboard` and `agent-learnings`.

| Skill                                                                             | Use it when                                                                                      |
| --------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| [`distill`](plugins/agent-journaling/skills/distill/SKILL.md)                     | Turning journal entries into tickets, rules, tests, and learnings to save or archive.            |
| [`journal`](plugins/agent-journaling/skills/journal/SKILL.md)                     | Something cost time or a retry: journal it, and save a learning once its cause is verified.      |
| [`promote-learnings`](plugins/agent-journaling/skills/promote-learnings/SKILL.md) | A pull request merged or closed: promote, fold, or archive its branch learnings.                 |
| [`recall`](plugins/agent-journaling/skills/recall/SKILL.md)                       | Before planning, reviewing, or debugging: search saved learnings once, or journals without them. |
| [`skill-feedback`](plugins/agent-journaling/skills/skill-feedback/SKILL.md)       | Turning journal friction into changes to the skill, `AGENTS.md`, or doc at fault.                |

### Evals

Every skill has [eval cases](evals) run with
[`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals), with and without the plugin.

<!-- evals:headline -->

- **347 cases** across 69 skills.
- **Pass rate with the plugin:** 91%; weighted by priority (critical, high, medium, low = 4, 3, 2, 1): 91%. Over the 347 cases that ran every planned attempt.
- **With the plugin:** mean score 0.90.
- **Without it:** mean score 0.42, over the 347 cases measured both ways.
- **239 cases** are ones the model fails unaided. The other 108 it already gets right: 13 check that a skill stays out of the way, and 95 show at most that the skill loads.
- **326 of 347 cases** meet their target: critical 8 of 10, high 47 of 49, medium 246 of 263, low 25 of 25. The rows come from different runs, and a row with fewer attempts than planned stopped early: read it as a verdict, not a rate.
- **Loading** is counted for every case of 69 of 69 skills, and 55 of those load in at least 80% of attempts. For 0 more it is counted for some cases only, which does not show the skill meets the target. Under it on what was counted: `agent-coordination`, `debugging`, `deciding-or-asking`, `documentation`, `implementing-changes`, `incident-response`, `journal`, `performance-measurement`, `postgres-node-performance-tuning`, `recall`, `resuming-work`, `static-code-analysis`, `status-reports`, `technical-writing`.

<!-- /evals:headline -->

Every score was measured after the skills were split into plugins on 2026-11-26, with only the
case's own plugin installed. [`evals/EVALS.md`](evals/EVALS.md) names the run behind each row. It also shows which `agent-journaling` cases have run.

Scores by skill are in [`evals/README.md`](evals/README.md), every case in
[`evals/EVALS.md`](evals/EVALS.md), and planned work in [`ROADMAP.md`](ROADMAP.md). Each run is
recorded in the description of the pull request that made it; runs through #298 (2026-12-12) are in
the last version of [`evals/HISTORY.md`][history], deleted that day.

## License

[MIT](LICENSE)

[history]: https://github.com/jongleberry/ratchet-stack/blob/b65d8a4d7951bd86f81cd4bb72feab02f2a3f3bf/evals/HISTORY.md
