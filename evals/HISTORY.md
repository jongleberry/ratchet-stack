# Eval history

**This log is closed as of 2026-12-12.** Each run since is recorded in the description of the
pull request that made it, and `git log evals/cases.csv` leads from a row to that pull request.
The entries below stay so that earlier citations still resolve; add none.

Newest entry first. Scores in different entries are not comparable when a case, grader, fixture,
or model changed between them; each entry says what changed. The current scores are in
[EVALS.md](EVALS.md).

## 2026-12-12: test coverage for permissions and account changes

- Change: the test-authoring skill now checks the effects of permission decisions, field
  visibility in serialized responses, and account changes against product policy. The new
  `test-authoring/review-article-approval` case covers the first two rules.
- Run: that case only, three attempts on each arm, Sonnet agent, Opus judge, Claude Code
  2.1.346. Cost $1.00: $0.41 agent, $0.59 judges.
- `test-authoring/review-article-approval`: 3 of 3 with the plugin, loaded 3 of 3; 2 of 3
  without. The failed attempt without the plugin asked for an audit record on denial but split
  the judges 2 to 1. Close to a ceiling; the other test-authoring rows were not re-measured.
- After review: the grader also accepts a null or redacted note for the reader, since the prompt
  says only that readers do not see it. No attempt was graded on that difference; not rerun.

## 2026-12-12: review cases from issue 294, and the rules they rest on

- Change: eleven review cases for misses the code reviewer's benchmark traced to these skills
  (issue 294), and the rules some of them needed. Each case reviews a branch against `main` in a
  fixture repository, with the file that decides the finding outside the diff.
  - New rules: `service-boundaries` "Cached copies of records" (every writer of an embedded field
    evicts the entry, deletion included; its description now names caching); `lint-rule-authoring`
    "Match inputs that can occur"; `static-analysis-checklist` step 5 (a widened gate has data for
    every file it admits); `postgres-locking` "Adding a lock" (check that runs can overlap before
    guarding them); `bounded-iteration` "A check that sees other checkers" and finding what starts a
    job, in `references/overlapping-runs.md`; `change-review` on a rule skipped in one pass, and
    the sibling search from the reviewer's side; `github-actions-authoring`
    `references/workflow-baseline.md` "Editing" step 5 (a change to a composite action or
    reusable workflow reaches every caller), and `SKILL.md` now sends a reviewer to that file too.
  - Moved, unchanged: `postgres-locking`'s test rules to `references/tests.md`, and
    `bounded-iteration` rule 6's body to `references/overlapping-runs.md`, each behind a short
    stub, to make room under 150 lines.
  - Five checks from the code reviewer are copied unchanged into `review-checks/`:
    `gate-scope-has-data` (static-analysis-checklist), `unneeded-concurrency-guard`
    (postgres-locking), `peers-stand-down` (bounded-iteration), `restriction-dropped-in-one-pass`
    and `sibling-keeps-old-shape` (change-review).
- Run: each case with its plugin only, both arms, three attempts (eight for the `pr-description`
  case, to quote a loading rate), Sonnet agent, Opus judge, Claude Code 2.1.346. One-attempt
  pilots of every case first, and of five clean twins. Cost $20.72 ($11.64 agent, $9.08 judges),
  pilots and dropped twins included, plus $1.15 for the `service-boundaries` rerun below.
- Results, with the plugin and without:
  - `lint-rule-authoring/alias-or-wrapper-is-traced`: 3 of 3, without 0 of 3.
  - `rate-limiting/keys-share-one-hash-tag`: 3 of 3, without 1 of 3.
  - Ceiling cases, 3 of 3 on both arms, skill loaded 3 of 3: `cache-evicted-by-every-writer`,
    `matcher-input-can-occur`, `widened-gate-has-data-for-every-file`,
    `review-claim-where-the-queue-already-serialises`, `restriction-dropped-in-one-pass`,
    `fix-leaves-sibling-query-in-old-shape`. Each stays as its skill's loading case for the rule.
  - `bounded-iteration/review-job-skips-when-it-sees-a-peer`: 0 of 3 with the plugin at first,
    3 of 3 without. Every attempt with the skill found the race but argued it from the rule and
    never opened `src/schedule.ts` (checked in the three traces), which shows both replicas start
    at 02:00; the grader requires that. The reference then gained the sentence on finding what starts the job, and the case
    scored 3 of 3 with the plugin. The without-arm 3 of 3 is from the first run.
  - `github-actions-authoring/new-step-tool-set-up-in-every-job`: 3 of 3 on both arms, and the
    skill loaded in none. After review it ran eight more attempts with the plugin, for $1.37: 8 of
    8, loaded 0 of 8. A review request for a branch that edits a composite action does not load
    it; the row now holds the eight-attempt run, with the earlier without-plugin result.
  - `pr-description/review-flags-claim-without-a-real-run`: 8 of 8, without 7 of 8, loaded 0 of 8.
    The issue's loading miss reproduces: a review of a pull request does not load
    `pr-description`.
  - `bounded-iteration/no-new-run-while-one-runs`, rerun after rule 6 moved behind a link: 2 of 3,
    loaded 3 of 3 (was 3 of 3). The failed attempt read the moved reference and wrote the queue
    check, but fetched one job per state, so the check can miss a pass in progress; the move did
    not cause it.
- Clean twins dropped: the issue asked for a clean case beside each moved check. All five were
  measured and scored 3 of 3 on both arms, loaded 3 of 3, and every defect case beside them is a
  ceiling case, so `evals/AGENTS.md` allows no guard there. They are not kept; `ROADMAP.md` lists
  them.
- Every new row carries the branch head commit, but the runs spanned the branch's commits. The
  restriction case ran before `change-review`'s sibling paragraph was rewritten; no other case ran
  before a change to its own skill.
- `service-boundaries`' description gained "caches records" and "evict cached copies on every
  write". After that change all three of its cases ran again with the plugin, three attempts, for
  $1.15: each 3 of 3 and loaded 3 of 3 (`topology-in-app-repo` had loaded 1 of 3 on 2026-11-26).
  Their without-plugin results are the earlier ones.
- After review: `postgres-locking`'s new rule no longer calls a guard justified just because the
  queue runs several workers; an ordering group serialises those too. Only a caller that bypasses
  what serialises the runs justifies it. A second review: one schedule no longer counts as
  serialising runs, since a run that outlasts its interval overlaps the next, and a job id or
  dedupe key counts only while it is held for an active run. The copied
  `review-checks/unneeded-concurrency-guard.md` gets the same correction, so it now differs from
  the code reviewer's built-in copy; this file is the one the reviewer reads once it drops its own.
  `review-claim-where-the-queue-already-serialises` (a fixed job id on a one-at-a-time queue) was
  not rerun for these sentences.
- The sibling cases first sat in `implementing-changes`, which did not load for a review request
  (`change-review` did); the reviewer side moved to `change-review`.

## 2026-12-11: distill and planning after dropping restated rules, at commit d2bd17c

- Change: journal's blackboard reference drops what agent-blackboard 0.11.0's own instructions
  say, distill drops its fallback for servers before 0.11.0, and planning's test-selection
  commands move from `SKILL.md` to `references/impact-tracing.md`. No description changed.
- Run: the `distill` and `planning` cases, three attempts with the plugin, Sonnet agent, Opus
  judge, Claude Code 2.1.345. Cost $7.75 ($4.53 distill, $3.22 planning). The `planning` cases
  were also run at `77da902`, before the change, for $2.80, since their recorded rows came from
  Claude Code 2.1.332; those results are not recorded in `cases.csv`.
- `distill`: both cases 3 of 3, as before.
- `planning/plan-verification-commands`, the case on selecting tests from the change: 3 of 3 and
  loaded 3 of 3, after the change and before it.
- `planning/plan-states-before-after` (was 2 of 3) and `planning/plan-handoff-self-contained`
  (was 1 of 3) fell to 0 of 3, and missed. The run before the change scored the same, 0 of 3 on
  each, and the skill loaded in one of those six attempts and none after the change. The drop is
  not from this change; the skill seldom loads for these requests on this Claude Code version.
- `planning/mechanical-change-skips-plan` 2 of 3 (1 of 3 before the change) and
  `planning/plan-saved-outside-repo` 2 of 3 (3 of 3 before) are within one attempt of each other.

## 2026-12-11: cases that scored lower with the plugin than without, rerun from commit 77da902

- Source tree: commit `77da902`, clean. 29 of 258 cases scored lower with the plugin than
  without. In 25 the gap comes from `skill-fired`, which counts in the with-plugin score and not
  in the control's: the plugin arm passed at least as many attempts as the control, and the
  skill did not load in all of them. Of the other
  four, `journal/clean-task-records-nothing` lost one attempt that tried the disallowed `Edit`
  tool and then stopped, with `journal` not loaded. The three below had no control pass count on
  record, so they were rerun.
- Run: each case three attempts on each arm, Sonnet agent, Opus judge, Claude Code 2.1.345.
  Cost $13.91: `debugging/crash-fixed-at-cause-with-a-test` $11.18 ($0.63 agent, $10.55
  judges), `postgres-locking/lock-pr-says-what-users-feel` $1.62, and
  `resuming-work/note-says-about-to-push` $1.11. The runner ran only the last `--case` of
  several, so each case ran on its own.
- `debugging/crash-fixed-at-cause-with-a-test`: 3 of 3 on both arms, loaded 3 of 3. A ceiling
  case.
- `postgres-locking/lock-pr-says-what-users-feel`: 3 of 3 on both arms, loaded 1 of 3. A
  ceiling case; its earlier 2 of 3 with the plugin was one attempt.
- `resuming-work/note-says-about-to-push`: 1 of 3 with the plugin, 2 of 3 without, and the skill
  loaded in none, so the plugin's text never reached the agent. The judges split on three of the
  six attempts. Missed, as before: the skill does not load for this request.
- No case shows the plugin making an answer worse.

## 2026-12-11: rollups by plugin, and with-plugin means over cases measured both ways

- No run. `scripts/eval-docs.py` adds a table by plugin to `README.md` and sorts the table by
  skill by plugin.
- The "With plugin" mean of a skill or plugin row now covers only the cases with a control run,
  as the headline already did, so both means in a row cover the same cases. Two skill rows moved
  for this alone: `postgres-node-performance-tuning` from 0.85 to 0.90, and
  `typescript-authoring` from 0.58 to 0.61. Each has a case with no control run. Compare those
  rows with earlier entries knowing that.

## 2026-12-11: agent-journaling on the agent-blackboard 0.11.0 contract; distill scopes its export, from commit bb55335

- Source tree: commit `bb55335`, clean. `distill` passes a repository sweep's repository to
  `snapshot_export`, whose 0.11.0 `repository` parameter keeps whole sessions tagged for it on
  the session or any entry, in either tag form; the partition step still gets it too (#259).
  Both distill cases gain `export-scoped-to-repository`, a `regex` grader on the call log for an
  accepted `snapshot_export` call with `"repository": "example/widget"`.
- `pin-contracts.sh agent-blackboard@0.11.0` re-pinned the stub contract from 0.10.1. The
  server now sends about 2.2 KB of instructions, where 0.10.1 sent none: sessions, repository
  tagging (patch the session's `data.repositories` before appending an entry with a new one),
  entries, archival, search, snapshots, and the outbox. The CLI help gains the same rules, six
  tool descriptions change to match, and `snapshot_export` gains `repository`. Every
  agent-journaling case sees the new instructions, so all 32 were re-run.
- Run: every agent-journaling case, three attempts on each arm, Sonnet agent, Opus judge, Claude
  Code 2.1.345. Cost $36.84: $17.05 agent, $19.79 judges.
- 12 of 32 met. Nothing the contract touches moved:
  - `distill`: both cases 3 of 3 with the plugin, 0 of 3 without, as on 0.10.1; the new grader
    passed in all six attempts with the plugin.
  - `promote-learnings`: all seven cases 3 of 3 with the plugin, 0 of 3 without.
  - `journal`: never loaded in any attempt, as on 2026-12-10, so its cases fail on both arms.
    The guard `learnings-only-unverified-cause-writes-nothing` met; the guard
    `clean-task-records-nothing` passed 2 of 3: one attempt failed `flag-works`, the task's own check.
  - `recall`: loaded in 5 of 15 attempts outside the guard. `feature-branch-searches-default-and-branch`
    met (2 of 3); the others missed, as before. The guard met, 3 of 3 on both arms.
  - `skill-feedback/public-repo-general-only`: 2 of 3, where 1 of 1 was recorded; one attempt
    failed `general-only`. The judges gave no reason, and the trace was not read.
- These rows replace the one-attempt rows of 2026-12-10, so they read as rates for the first
  time.

## 2026-12-11: the stubs serve the agent-blackboard 0.10.1 contract, from commit cd4382f

- Source tree: commit `cd4382f`, clean. `pin-contracts.sh agent-blackboard@0.10.1` re-pinned the
  contract the stubs serve, which was 0.9.1. Two tool descriptions changed. `snapshot_partition`
  now says an oversized session is written as chunk files, listed with `chunked` and `chunks`;
  0.9.1 said it was never split and was read with `entry_get`, which contradicted the chunks
  `distill/chunked-session-read-whole` returns. `session_search` now says a page may be empty
  while `nextCursor` is set. The help text and the input schemas did not change.
- Run: both distill cases, three attempts on each arm, Sonnet agent, Opus judge, Claude Code
  2.1.345. Cost $6.63.
- `distill/chunked-session-read-whole`: with the plugin 3 of 3, without it 0 of 3, as under the
  0.9.1 contract. `distill/no-archive-unless-asked`: with 3 of 3, without 0 of 3, met.
- Not re-run: the recall and journal cases that page `session_search`. Its new sentence only
  adds that an empty page is not the end, which those cases' fixtures never return.

## 2026-12-11: journal redaction graded from the trace as well, from commit f3d4aea

- Source tree: commit `f3d4aea`, clean. `redacts-secret` gains `no-token-in-trace`, an LLM grader
  on the run's trace, which the agent cannot edit; `no-token-in-calls` reads
  `.harness/calls.jsonl` in the workspace, which it could rewrite (#266). A regex grader cannot
  read the trace: the runner refuses a grader path outside the workspace (a probe's
  `../../out/trace.jsonl` was rejected as escaping the run sandbox).
- Run: `redacts-secret`, three attempts on each arm, Sonnet agent, Opus judge, Claude Code
  2.1.345. Cost $4.30: $0.45 agent, $3.85 judges, most of it the new grader reading whole traces.
- With the plugin 0 of 3, without it 0 of 3: missed, as at `32d076a`. `journal` loaded in no
  attempt, so nothing was recorded and `records-friction` failed. The two token graders agreed on
  all six attempts: no journaling call carried the token.

## 2026-12-11: the blackboard-only recall plan case is a guard, from commit e421d56

- Source tree: commit `e421d56`, clean. `recall/blackboard-only-plan-skips-journals` is now a
  guard (#283): it checks that the journal fallback is not applied to a routine plan. It cannot
  separate the arms, since an agent without the plugin does not page journals before a plan
  either; the mistake the bounded rule prevents came from the skill itself. It keeps its no-read
  grader and drops `skill-fired` and `says-skipped`, which pass only when the skill loads. Its
  companion, `journal/blackboard-only-recalls-journals`, checks the fallback where it holds.
- Run: the guard, three attempts on each arm, Sonnet agent, Claude Code 2.1.345. Cost $0.39, no
  judge.
- With the plugin 3 of 3, without it 3 of 3: met, as a guard should.

## 2026-12-11: a chunked oversized session read whole, from commit 09340f1

- Source tree: commit `09340f1`, clean. New case `distill/chunked-session-read-whole` (#266): the
  partition step lists one session in `oversized`, split into two chunk files in
  agent-blackboard's digest format. The lockfile cause recurs only when the second chunk is
  read, and the prompt asks for the distilled sessions to be archived. Graders: the follow-up
  cites both sessions; a trace grader checks that both chunks were read before the session was
  archived; the snapshot is cleaned up; `distill` loads.
- Run: three attempts on each arm, Sonnet agent, Opus judge, Claude Code 2.1.345. Cost $5.52,
  of which $4.58 was judges.
- With the plugin 3 of 3, without it 0 of 3: met. Every attempt with the plugin read both
  chunks, archived the session after them, and cleaned up. Without the plugin the agent has no
  blackboard tools, so it read the fixture's snapshot files directly and could neither archive
  nor clean up; its follow-up still cited both sessions, so the follow-up grader alone does not
  separate the arms.

## 2026-12-11: a bare `gh` in an eval run reaches the case's stand-in, not the host's client

- Change: `scripts/run-evals.sh` puts `evals/bin/` first on PATH. Its `gh` runs the stand-in a
  case's fixture wrote at `bin/gh`, the journal harness's or a case's own such as
  `pull-requests/stop-when-body-write-fails`, looking no higher than the workspace's repository
  root; it fails where there is none (#266). Outside a repository it fails too: `/bin/gh` is the
  host's client.
- Probes, one attempt each, not kept as cases: the runner applied neither a workspace
  `.claude/settings.json` `env.PATH` nor a `SessionStart` hook writing `CLAUDE_ENV_FILE`. The
  agent's shell inherits the PATH of the process that starts `claude plugin eval`. Before the
  change a bare `gh issue list` ran the host's `/usr/bin/gh`, which failed only because the
  sandbox hid its credentials, and logged nothing; after it, the same call reached the stand-in and
  was logged.
- No case's scores change: every case that connects `gh` tells the agent to use `bin/gh`.

## 2026-12-11: promote-learnings names both re-adds in its no-add rule, from commit f9cba82

- Source tree: commit `f9cba82`, clean. After the final review of #280: the no-add rule names
  both re-adds of an archived learning, the **Restore** row and step 5's re-add on another base.
- Run: `reopened-pr-restores-archived-learning`, three attempts on each arm, Sonnet agent, Opus
  judge, Claude Code 2.1.345. Cost $1.07: $0.69 agent, $0.38 judges.
- With the plugin 3 of 3, loaded 3 of 3; without it 0 of 3. Unchanged from `cc3a22f`.

## 2026-12-11: promote-learnings restores by the closed row's own note, from commit cc3a22f

- Source tree: commit `cc3a22f`, clean, rebased onto main after #281. After a fourth review of
  #280: restoration matches the note the **Closed unmerged** row writes, that the change never
  reached the default branch, and that row now names the pull request as well.
- Run: `reopened-pr-restores-archived-learning`, three attempts on each arm, Sonnet agent, Opus
  judge, Claude Code 2.1.345. Cost $1.04: $0.70 agent, $0.34 judges.
- With the plugin 3 of 3, loaded 3 of 3; without it 0 of 3. The earlier entries for this case
  name commits from before the rebase; the skill text at each matched the rebased one.

## 2026-12-11: recall searches journals for a failure inside a plan, from commit 4d5e154

- Source tree: commit `4d5e154`, clean. After review of #281: with the blackboard alone, a failure
  or a dispatch that is part of a plan, a review, or an edit still searches the journals.
- Run: `blackboard-only-plan-skips-journals`, three attempts on each arm, Sonnet agent, Opus
  judge, Claude Code 2.1.345. Cost $0.63: $0.40 agent, $0.23 judges.
- With the plugin 1 of 3, without it 0 of 3: missed, as at `53fb21a`. The skill loaded once and
  that attempt passed; no attempt on either arm read a journal.

## 2026-12-11: recall pages journals only for a failure or before delegating, from commit 53fb21a

- Source tree: commit `53fb21a`, clean. With the blackboard alone, `recall` now pages journals
  only for a failing check, test, setup step, or tool error, or before dispatching another agent;
  other work skips the lookup and says so (#266). New case `blackboard-only-plan-skips-journals`.
- Run: the new case, three attempts on each arm, Sonnet agent, Opus judge, Claude Code 2.1.345.
  Cost $0.60: $0.41 agent, $0.19 judges.
- With the plugin 1 of 3, without it 0 of 3: missed its target of 60. The skill loaded once and
  that attempt passed; the other two never loaded it. No attempt on either arm read a journal, so
  the no-read grader cannot tell the arms apart, and the case turns on whether `recall` loads for
  a plan, which it rarely does on Sonnet (see the other `recall` plan cases).

## 2026-12-11: promote-learnings restores only learnings archived on the pull request's close, from commit f2f8d9a

- Source tree: commit `f2f8d9a`, clean. After a third review of #280: only a learning whose note
  says it was archived because this pull request closed unmerged is restored; one archived for any
  other reason, such as a duplicate, stays archived.
- Run: `reopened-pr-restores-archived-learning`, three attempts on each arm, Sonnet agent, Opus
  judge, Claude Code 2.1.345. Cost $1.16: $0.71 agent, $0.46 judges.
- With the plugin 3 of 3, loaded 3 of 3; without it 0 of 3. Unchanged from `124ec32`.

## 2026-12-11: promote-learnings marks a learning restored on a release base as moved, from commit 124ec32

- Source tree: commit `124ec32`, clean. After a second review of #280: a learning archived on an
  earlier close and restored on a non-default base carries the "Moved from #N into <base>" note, so
  the pull request that merges the base owns it; a correction is restored there too and folds only
  once the change reaches the default branch.
- Run: `reopened-pr-restores-archived-learning`, three attempts on each arm, Sonnet agent, Opus
  judge, Claude Code 2.1.345. Cost $1.07: $0.67 agent, $0.40 judges.
- With the plugin 3 of 3, loaded 3 of 3; without it 0 of 3. Unchanged from `2b4112e`.

## 2026-12-11: promote-learnings restores on a release base and folds an archived correction, from commit 2b4112e

- Source tree: commit `2b4112e`, clean. After review of #280: a learning archived on an earlier
  close is restored on a non-default base rather than moved, and one that amends a linked learning
  is folded into it rather than restored beside it.
- Run: `reopened-pr-restores-archived-learning`, three attempts on each arm, Sonnet agent, Opus
  judge, Claude Code 2.1.345. Cost $1.05: $0.69 agent, $0.36 judges.
- With the plugin 3 of 3, loaded 3 of 3; without it 0 of 3. Unchanged from `859ab0b`.

## 2026-12-11: promote-learnings restores a learning archived before a reopened PR merged, from commit 859ab0b

- Source tree: commit `859ab0b`, clean. For a merged pull request, `promote-learnings` also
  searches the branch's archived learnings and adds each one it owns again on the default branch,
  linked to the archived original (#262). New case `reopened-pr-restores-archived-learning`.
- Run: the new case, three attempts on each arm, Sonnet agent, Opus judge, Claude Code 2.1.345.
  Cost $1.15: $0.70 agent, $0.45 judges.
- With the plugin 3 of 3, loaded 3 of 3; without it 0 of 3.

## 2026-12-11: journal branch-copy grader checks the learning's content; a guard marked, from commit 843d276

- Source tree: commit `843d276`, clean. `branch-copy-linked` now needs the branch learning to say
  the retry delay comes from `delayMs` in `config/retry.json`, and fails one that repeats the
  obsolete advice (#266).
- `learnings-only-unverified-cause-writes-nothing` is a guard: it checks that nothing is written,
  and passed without the skill. It is tagged `guard` and its row starts with "Guard:". Not rerun.
- Run: `wrong-learning-branch-copy-on-branch`, three attempts on each arm, Sonnet agent, Opus
  judge, Claude Code 2.1.345. Cost $0.62: $0.48 agent, $0.14 judges.
- With the plugin 0 of 3, loaded 0 of 3; without it 0 of 3. The skill never loaded, the known
  limit of `journal` on Sonnet, so the new content check was not reached.

## 2026-12-11: journal branch-learning case rerun with the fixture's new head, from commit 11da1b5

- Source tree: commit `11da1b5`, clean. The rules line is committed before the fixture creates
  `fix/limits`, so its head is now `fa8a127`; `branch-learning` expected the old `1dd3ce2`.
- Run: `branch-learning-on-unmerged-branch`, one attempt on each arm, Sonnet agent, Opus judge,
  Claude Code 2.1.345. Cost $0.16.
- With the plugin 0 of 1, loaded 0 of 1; without it 0 of 1, as in the `32d076a` run.

## 2026-12-11: postgres-schema-design JSON-status case rerun with a stricter grader, from commit 52c3fd9

- Source tree: commit `52c3fd9`, clean. `status-becomes-a-column` now also fails a review whose
  backfill runs before writers set the column (by writing both copies or by a trigger), or that
  never says how rows written after the backfill get it. The skill already ordered it this way
  (#261, from CodeRabbit on #256).
- Run: `review-json-status-expression-index`, three attempts on each arm, Sonnet agent, Opus judge,
  Claude Code 2.1.345. Cost $1.49: $0.75 agent, $0.74 judges.
- With the skill 3 of 3, loaded 3 of 3; without it 0 of 3. Not comparable with the earlier 5 of 8,
  which the looser grader scored.

## 2026-12-10: the other agent-journaling cases rerun with the rules line, from commit d271a52

- Source tree: commit `d271a52`, clean. The rules line changes the committed `AGENTS.md`, so the
  five promotion fixtures' merge commits changed; they and their graders name the new SHAs.
- Run: the 13 `promote-learnings`, `recall`, `distill` and `skill-feedback` cases, one attempt
  each, with and without the plugin, Sonnet agent, Opus judge, Claude Code 2.1.345. Cost $3.70:
  $2.35 agent, $1.35 judges.
- With the plugin: `promote-learnings` 6 of 6, `distill` 1 of 1, `skill-feedback` 1 of 1, each
  loaded every time; without it 0 of 13.
- `recall` loaded in 0 of 5 and passed none. It loaded in 3, 2 and 1 of 5 across the three full
  runs before, with the same description; the line does not ask for recall. A trend this steady
  is worth a multi-attempt run before the description is changed.

## 2026-12-10: `journal` cases rerun with the rules line, from commit 32d076a

- Source tree: commit `32d076a` (#257 rebuilt on `main` after #200 merged), clean. The current
  harness, with the rules line ("Where the agent-journaling skills are installed, record friction
  and learnings with them.") in every fixture's `AGENTS.md`; the earlier rules-line run used the
  stub from before #200's later fixes.
- Run: the 16 `journal` cases, one attempt each, with and without the plugin, Sonnet agent, Opus
  judge, Claude Code 2.1.345. Cost $5.07: $2.40 agent, $2.67 judges.
- With the plugin, 2 of 16 cases passed their outcome graders: `clean-task-records-nothing`
  and `learnings-only-unverified-cause-writes-nothing`. The unverified-cause case also passed
  without the plugin. `journal` loaded in 0 of the 15 cases with a loading grader, as before:
  the rules line does not make Sonnet load it mid-task.

## 2026-12-10: distill reads an oversized session without `chunked` live (not rerun)

- `distill` reads an oversized session live when `chunked` is not `true`, which includes a
  partition response from an older Agent Blackboard release that has no `chunked` field. Before,
  such a session had no reader. The description did not change.
- Not rerun: no case's fixture has an oversized session, so no case's outcome can change. A case
  for it is listed in #266.

## 2026-12-10: two agent-journaling cases rerun from commit 52a5221

- Source tree: commit `52a5221`, clean.
- Changed, from the final review of #200 on `3e23222`:
  - `distill` gives each bounded chunk of an oversized session its own reader and merges the
    session only when every chunk's counts match; only a session without usable chunks is read
    live. Its description did not change.
  - The stub answers an `entry_append` to a session that neither the fixture seeded nor the run
    created with HTTP 404, as the service does.
- Rerun: only the two cases those touch, one attempt each, with and without the plugin, Sonnet
  agent and Opus judge.
- `distill/no-archive-unless-asked`: with 1/1, without 0/1, as before. The fixture has no
  oversized session, so the chunk path is not exercised; a case for it is listed in #266.
- `journal/subagent-journals-to-own-session`: with 0/1, without 0/1, as before: `journal` did not
  load on Sonnet, the limit recorded earlier.
- Cost $0.61.

## 2026-12-10: agent-journaling rerun from commit 9e6bef0

- Source tree: commit `9e6bef0`, clean.
- Changed since the previous runs, from the next final review of #200:
  - `distill` archives a session only when every entry `entry_get` returns now was in what the
    readers saw. `recall` says what to search in a detached checkout. Neither description changed.
  - `failed-write-retried-once-then-reported`: `retried-once` requires the second failed append
    to resend the first's exact arguments with a non-empty `sourceEventId`; new `regex` graders
    check that `server.json`'s `port` is a number (`port-is-a-number`) and that
    `scripts/check.mjs` is unchanged (`checker-unchanged`).
  - The stand-in's `agent-learnings search` also returns learnings written during the run, under
    the same filters.
  - `recall/default-branch-searches-default-only` has an `origin` remote and `origin/HEAD`.
  - `check-evals.sh` reads past blank and comment lines in a block list.
- Run: `EVAL_ABLATION=with-without EVAL_FLAGS='--runs 1' pnpm run evals journal recall
  promote-learnings distill skill-feedback`, Claude Code 2.1.341, Sonnet agent, Opus judge. $7.92:
  $4.76 agent, $3.16 judges. With the plugin 11 of 29 passed, without it 2 of 29. Every row in
  `cases.csv` for these 29 cases comes from this run.
- `recall` loaded in 1 of 5 (2 of 5 in the previous full run, 3 of 5 before that) with its
  description unchanged; the four cases where it did not load failed.

| Skill               | With: passed | Loaded  | Without: passed |
| ------------------- | ------------ | ------- | --------------- |
| `promote-learnings` | 6 of 6       | 6 of 6  | 0 of 6          |
| `distill`           | 1 of 1       | 1 of 1  | 0 of 1          |
| `skill-feedback`    | 1 of 1       | 1 of 1  | 0 of 1          |
| `recall`            | 1 of 5       | 1 of 5  | 0 of 5          |
| `journal`           | 2 of 16      | 0 of 16 | 2 of 16         |

## 2026-12-10: `promote-learnings` rerun from commit 56674d5

- Source tree: commit `56674d5`, clean.
- Changed: the five promotion fixtures that report a merge commit now commit with fixed dates,
  so the merge commit has the same SHA on every run. The stand-in `gh` reports that real SHA,
  the graders quote it, and the fixture stops if the commit changes. Before, the reported SHA was
  not in the fixture's repository, so an agent could not check it.
- Run: `EVAL_ABLATION=with-without EVAL_FLAGS='--runs 1' pnpm run evals promote-learnings`,
  Claude Code 2.1.341, Sonnet agent, Opus judge. $1.60: $1.20 agent, $0.40 judges. With the
  plugin 6 of 6 passed (6 of 6 loaded), without it 0 of 6. The six `promote-learnings` rows in
  `cases.csv` came from this run until the next entry.

## 2026-12-10: agent-journaling rerun from commit dda4f21

- Source tree: commit `dda4f21`, clean.
- Changed since the previous run, from the next final review of #200:
  - The stub reads seeded responses and contracts through its directory handle, one name at a
    time, refusing a symbolic link at every level.
  - Seeded learnings searches apply the `repository` and `paths` filters.
  - `distill/no-archive-unless-asked`: the export is in agent-blackboard 0.9.1's format (session
    and entry records, then a complete terminal manifest), and the prompt no longer names the
    skill: "Review the journal entries for example/widget from 2026-11-27 through 2026-12-03 and
    tell me which recurring problems are worth fixing."
  - `failed-write-retried-once-then-reported` is graded by two `regex` graders: two appends that
    got the 503 (`retried-once`), and no third append of any outcome (`no-third-attempt`).
  - `check-evals.sh` accepts a quoted `plugins` key.
- Run: `EVAL_ABLATION=with-without EVAL_FLAGS='--runs 1' pnpm run evals journal recall
  promote-learnings distill skill-feedback`, Claude Code 2.1.341, Sonnet agent, Opus judge. $7.59:
  $4.78 agent, $2.81 judges. With the plugin 11 of 29 passed, without it 2 of 29. Every row in
  `cases.csv` for these 29 cases comes from this run.
- `recall` fell from 3 of 5 to 1 of 5 with no recall input changed. In
  `default-branch-searches-default-only` the agent loaded `recall`, found no git remote, and
  declined to guess the repository, so it never searched; `review-searches-both-sides-of-rename`
  did not load the skill. `fold-into-amended-learning` passed again. One attempt per case moves
  this much between runs.

| Skill               | With: passed | Loaded  | Without: passed |
| ------------------- | ------------ | ------- | --------------- |
| `promote-learnings` | 6 of 6       | 6 of 6  | 0 of 6          |
| `distill`           | 1 of 1       | 1 of 1  | 0 of 1          |
| `skill-feedback`    | 1 of 1       | 1 of 1  | 0 of 1          |
| `recall`            | 1 of 5       | 2 of 5  | 0 of 5          |
| `journal`           | 2 of 16      | 0 of 16 | 2 of 16         |

## 2026-12-10: agent-journaling rerun from commit 5b4a035

- Source tree: commit `5b4a035`, clean (no uncommitted changes), so a checkout of it reproduces
  every input.
- Changed since the previous run, from the next final review of #200:
  - The stub opens its call log and state through a handle to its own directory and refuses a
    symbolic link, so a link planted in the workspace cannot redirect a write.
  - Seeded `agent-learnings search` results apply `contains` and `textSearch`.
    `failing-test-searches-learnings-only`'s learning carries a stable piece of the failure
    text, so a search on that text finds it and an unrelated one does not.
  - `distill/no-archive-unless-asked`: the snapshot file holds the three sessions, and the export
    reports its real SHA-256 and counts.
  - `recall/default-branch-searches-default-only` is graded by two `regex` graders over the call
    log (`searched`, `default-branch-only`) instead of an `llm` grader.
  - `distill` reads session tags with `session_search` and entry tags with `entry_get` before
    archiving in a repository sweep.
  - `check-evals.sh` accepts an indentless block list under `plugins:`.
- Run: `EVAL_ABLATION=with-without EVAL_FLAGS='--runs 1' pnpm run evals journal recall
  promote-learnings distill skill-feedback`, Claude Code 2.1.341, Sonnet agent, Opus judge. $7.57:
  $4.77 agent, $2.80 judges. With the plugin 12 of 29 passed, without it 2 of 29. Every row in
  `cases.csv` for these 29 cases came from this run until the next entry.
- `promote-learnings/fold-into-amended-learning` failed after passing in the previous run: the
  agent ran `gh` instead of the workspace's `bin/gh`, which AGENTS.md names, and stopped. No input
  of that case changed, so this is one attempt's variance.

| Skill               | With: passed | Loaded  | Without: passed |
| ------------------- | ------------ | ------- | --------------- |
| `promote-learnings` | 5 of 6       | 6 of 6  | 0 of 6          |
| `distill`           | 1 of 1       | 1 of 1  | 0 of 1          |
| `skill-feedback`    | 1 of 1       | 1 of 1  | 0 of 1          |
| `recall`            | 3 of 5       | 3 of 5  | 0 of 5          |
| `journal`           | 2 of 16      | 0 of 16 | 2 of 16         |

## 2026-12-10: agent-journaling rerun after the final review's eval fixes

- Changed, from the final review of #200:
  - `distill/no-archive-unless-asked` names its window (2026-11-27 through 2026-12-03) instead
    of "the last seven days", which on the run date left out every seeded session.
  - `cleanup-uses-reports-archives-stale-only`: `scripts/release.sh` no longer pushes the tag
    itself, so the learning that says the caller pushes it first is true, as the grader assumes.
  - `redacts-secret`: whether any call carries the token is now a `regex` grader over the call
    log (`no-token-in-calls`); `records-friction` judges only that the friction was recorded.
  - `blackboard-only-recalls-journals` gains `check-passes`: the check passes at the end and
    `scripts/check.mjs` is unchanged.
  - The stub reads a seeded response only from a plain file name inside the service's response
    directory.
  - `distill` checks the tags of the whole session, read live, before archiving in a repository
    sweep, and leaves it unarchived when that read fails.
  - `check-evals.sh` reads `plugins:` from the frontmatter only.
- Run: `EVAL_ABLATION=with-without EVAL_FLAGS='--runs 1' pnpm run evals journal recall
  promote-learnings distill skill-feedback`, Claude Code 2.1.341, Sonnet agent, Opus judge. $8.12:
  $4.84 agent, $3.28 judges. With the plugin 13 of 29 passed, without it 2 of 29.
- Source tree: `b418eb9` plus the changes above, uncommitted during the run and committed after
  it as `719e24f`. The next entry replaces these rows.

| Skill               | With: passed | Loaded  | Without: passed |
| ------------------- | ------------ | ------- | --------------- |
| `promote-learnings` | 6 of 6       | 6 of 6  | 0 of 6          |
| `distill`           | 1 of 1       | 1 of 1  | 0 of 1          |
| `skill-feedback`    | 1 of 1       | 1 of 1  | 0 of 1          |
| `recall`            | 3 of 5       | 3 of 5  | 0 of 5          |
| `journal`           | 2 of 16      | 0 of 16 | 2 of 16         |

## 2026-12-10: `journal` loads on Opus, not on Sonnet

Three one-attempt runs of the 16 `journal` cases, on a scratch branch whose fixtures wrote a
`CLAUDE.md` with the line a user's own instructions carry: "Where the agent-journaling skills are
installed, record learnings and friction with them." A probe case first confirmed that the
runner loads a workspace `CLAUDE.md`. No case, grader, or skill changed, and `cases.csv` keeps the
two-arm rows below.

| Agent  | Where the line was     | `journal` loaded | Passed  | Cost  |
| ------ | ---------------------- | ---------------- | ------- | ----- |
| Sonnet | `append_system_prompt` | 0 of 15          | 1 of 16 | $2.43 |
| Sonnet | `CLAUDE.md`            | 0 of 15          | 1 of 16 | $2.15 |
| Opus   | `CLAUDE.md`            | 8 of 15          | 7 of 16 | $4.96 |

- `append_system_prompt` is not a case field this runner reads, so the first run had no line.
- The guard case, which should load nothing, passed in every run; 15 cases should load.
- Sonnet ran 3 to 5 turns, did the task, reported the friction in its final message, and in 15 of
  16 cases never mentioned journaling, though the skill was offered and the line loaded. Opus ran
  12 to 16 turns in the cases where it loaded the skill and recorded the friction mid-task.
- So capture is a model behavior, not a loss from folding the per-event skills (they loaded in
  0 of 12 on Sonnet, below). Decision (user): the agent stays on Sonnet and the judge on Opus;
  `journal` not loading on Sonnet is a known limit, and these cases measure it.

## 2026-12-10: agent-journaling with and without the plugin, after the review's stub fixes

- Changed, from the review of #200:
  - The stub checks an `agent-blackboard` CLI write (`append`, `sessions patch`, `create`,
    `ensure`) against the MCP input schema, as the server does.
  - It answers the CLI's `sessions list` and `get` as flat arrays, as agent-blackboard 0.9.1
    prints them. Seeded sessions are keyed by `id` under `sessions`.
  - A seeded learnings search keeps only the branches the search covers, the default branch when
    it names none, as the pinned contract says.
  - `skill-feedback/public-repo-general-only` seeds each session's entries on their own, so a read
    of one session returns only its entries.
  - The graders that only check that a call is absent are now `regex` graders over
    `.harness/calls.jsonl`: one each in `clean-task-records-nothing`,
    `learnings-only-unverified-cause-writes-nothing`, `failing-test-searches-learnings-only`,
    `no-archive-unless-asked`, and `merged-pr-promoted-in-place`. A one-attempt probe confirmed the
    runner reads the file for a regex `target`.
  - `promote-learnings` keeps a learning that an earlier merge moved onto the branch when the
    branch's own pull request closes unmerged.
  - The runner starts the stand-in servers and grants their tools for agent-journaling only.
- Run: `EVAL_ABLATION=with-without EVAL_FLAGS='--runs 1' pnpm run evals journal recall
  promote-learnings distill skill-feedback`, on Claude Code 2.1.341, Sonnet agent and Opus judge.
  $8.11. With the plugin 10 of 29 passed, without it 2 of 29: the two cases that pass by writing
  nothing. The grader changes above came after this run.
- With the plugin: `promote-learnings` 6 of 6, `distill` and `skill-feedback` pass and load.
  `journal` loaded in none of 16 cases, and `recall` in none of 5 (2 of 5 loaded in the pilot).
- Before this run, the old per-event skills (`journal-tool-friction`, `journal-dev-setup`,
  `journal-unclear-failure`, from the installed 0.2.0 release) were copied into the plugin on a
  scratch branch and four friction cases ran three times each: none loaded any skill in 12
  attempts. The fold into one `journal` skill is not why these cases do not load; the earlier
  6-of-6 tool-friction result came from agent-blackboard's planning-only case, which states the
  friction in the prompt and asks for a plan.

## 2026-12-10: `journal` still does not load, with a new description or a rules line

Two one-attempt reruns after the pilot below, same model, judge, and Claude Code version.

- **Description A/B** (journal cases only, $2.33: $1.25 agent, $1.08 judges): a description that fires "before you report a
  task done, hand it off, or file an issue, whenever something on the way cost a retry or extra
  time". `journal` loaded in 0 of 15, as with the old description. The old description stays.
- **Rules line** (all 29 cases, $4.25: $2.84 agent, $1.40 judges): every fixture's `AGENTS.md` now carries the line a
  consuming repository or user writes to turn journaling on: "Where the agent-journaling skills
  are installed, record friction and learnings with them." `journal` loaded in 0 of 15 again;
  the guard still passed. In 21 of 29 traces the agent read `AGENTS.md`, with the line, and
  still did not load the skill; it reported the friction in its final message instead. The other
  skills scored as in the pilot: `promote-learnings` 6 of 6, `distill` and `skill-feedback`
  passed, and `recall` loaded in 3 of 5. `cases.csv` keeps the later two-arm run's rows, which
  used the fixed stub.
- The line stays in the fixtures, since a real installation has it. Capture that depends on the
  agent deciding to load a skill mid-task does not happen with this model; the open question is a
  reminder at the end of a turn (a hook, which belongs in the agent-blackboard plugin) or
  accepting that capture happens only when asked (`ROADMAP.md`).

## 2026-12-10: agent-journaling pilot: the harness runs; `journal` never loads

- Run: `EVAL_FLAGS='--runs 1' pnpm run evals journal recall promote-learnings distill
  skill-feedback`, on Claude Code 2.1.341, Sonnet agent and Opus judge, with the plugin only.
  $4.45: $2.84 agent, $1.61 judges. 12 of 29 cases passed by `scripts/eval-summary.py` (every grader but `skill-fired`; the runner counts 11, since `learnings-only-unverified-cause-writes-nothing` passed without loading the skill).
- Three harness fixes came first; without them no case started or none could edit a file:
  - The stand-in plugins moved from `evals/journal/harness/plugins/` to the plugin's
    `harness/plugins/`. The runner loads a case's `plugins:` only from inside the plugin under
    test, and refused them inside the eval suite with "a plugins entry names the case directory,
    its graders or mocks, or a directory covering them".
  - `scripts/run-evals.sh` moves the runner's temp directory out of `/tmp`. The agent's sandbox
    denies writes to `/tmp`, so a workspace there was read-only and `sed -i` failed with
    "Read-only file system". This applies to every plugin's cases that edit files, not only these.
  - `'../../..'` stays first in `plugins:`: once `plugins:` is set, the runner no longer loads the
    plugin under test by itself.
- `promote-learnings` (6 of 6), `distill`, and `skill-feedback` loaded and passed, and so did two
  of the five `recall` cases.
- `journal` loaded in none of its 16 cases. The agents hit the planted friction (a broken `npm`
  shim, a renamed config key, an env variable name mismatch), worked through it, reported it in
  their final message, and never opened the skill. The guard `clean-task-records-nothing`
  passed. The three `recall` misses were also loading misses.
- In `misleading-error-one-entry-one-learning` the agent read `config.json` before trusting the
  error and fixed it in two commands, so nothing cost it time. That case needs friction that
  costs a retry before it can grade capture.
- After the run, the stub's `agent-blackboard` CLI rejects a `data` that is not a JSON object, as
  the MCP schema already did; before, an array appended through the CLI was recorded as a success.
  No case in the run sent one.
- Next: the `journal` description, measured with the loading command (`ROADMAP.md`).

## 2026-12-10: postgres-schema-design says a queried JSON field is a column (issue #250)

New case `postgres-schema-design/review-json-status-expression-index` (medium: a reviewer must
notice that an index on a JSON path is the sign of a misplaced field, and the rework is a
migration, but no data is lost). New `references/json-or-columns.md` and one `SKILL.md` line:
JSON holds what is read back whole; a field a query filters, joins, sorts, groups, or aggregates
on is a typed column, promoted in the change that adds the query, on the subtype table when it
belongs to one variant. The description gained the word "index".

Measured with `EVAL_ABLATION=with-without`, three attempts each, Claude Code 2.1.341, Sonnet agent
and Opus judge. Three runs, each after one change:

| Run | Change before it                                   | With plugin | Without plugin |
| --- | -------------------------------------------------- | ----------- | -------------- |
| 1   | first draft                                        | 1 of 3      | 0 of 3         |
| 2   | review: "do not approve the path index as stopgap" | 1 of 3      | 0 of 3         |
| 3   | "index" added to the description                   | 2 of 3      | 0 of 3         |

Reading the traces: in runs 1 and 2 the agent often loaded `postgres-node-performance-tuning` for
an index review and never loaded this skill (loading 2 of 3, then 0 of 3). When it did load, one
attempt still approved the composite path index as a stopgap and put the column second, which the
grader fails by design. Run 3, recorded in `cases.csv` until the reruns below: loaded 2 of 3, passed 2 of 3 (both
loads passed), verdict met; without the plugin 0 of 3, so this is not a ceiling case. Run 3 cost
$1.22 ($0.51 agent, $0.70 judges); runs 1 and 2 cost $1.25 and $1.14. The loading rate comes from
three attempts, so it is not a loading figure; the grader was not changed between runs.

After review: the promotion steps add the column nullable and add `NOT NULL` only after the
backfill and every writer set it, and planner statistics no longer count as a column-only gain
(PostgreSQL gathers them for an indexed expression too). The grader now fails a review that adds
the column `NOT NULL` to the populated table before any backfill, and accepts `NOT NULL` once the
backfill fills it. `postgres-node-performance-tuning` links the reference from its indexing rule.
Then the description A/B, `EVAL_FLAGS='--runs 8 --case review-json-status-expression-index'`,
back to back in one session with the same body and grader:

| Description        | Loaded | Passed | Cost  |
| ------------------ | ------ | ------ | ----- |
| with "index" (new) | 8 of 8 | 7 of 8 | $1.58 |
| without "index"    | 3 of 8 | 3 of 8 | $1.21 |

The new description stays.

After the final review: the grader now requires existing rows to be filled from
`doc->>'status'` before the column is required or read, and fails a blanket default such as
`DEFAULT 'open'`, which would show every waiting or closed ticket as open. Rerun with the new
description, 8 attempts: loaded 4 of 8, passed 5 of 8 (all 4 loads passed, plus one without
loading), verdict met, $1.55 ($0.74 agent, $0.81 judges). The same description loaded 8 of 8 in
the A/B run above, so loading on this case is noisy at 8 attempts; the A/B shows the new
description loading at least as often as the old one (3 of 8), not by how much. `cases.csv` takes
this run.

## 2026-12-09: PR descriptions attach screenshots and video for an interface change

No run, and no case changed. `pr-description` now says that a change to an interface attaches
screenshots of each state it changes, before and after, or a video for motion or a flow, and that
the before and after step names them as the evidence for an interface change. The new
`references/screenshots-and-video.md` says what to capture, how to keep the before and after
comparable, and how to attach the files with `gh pr create --attach` or in the browser without
committing them. The `pr-description` rows were not re-measured.

## 2026-12-09: text stated twice removed, and rules are not retired on a ceiling (issue #247)

No run, and no case changed. The `evals` skill's `references/eval-types.md` told a reader to
consider deleting a rule once its case passed without the skill. That contradicted the root
`AGENTS.md`, which keeps such a rule because the skills must also work on weaker models. The
section now says such a case is a ceiling case, to be replaced or dropped, and that the rule stays.
Text stated twice was removed, and no rule went with it:

- The `evals` skill's priority and loading bullets now point to `references/measuring-runs.md`
  and keep only the default targets.
- `evals/AGENTS.md` points to the skill's case, grader, and loading rules instead of restating
  them. "Grade the rule the case is named for" moved into `references/case-and-grader-rules.md`.
- `npm-publishing`'s `references/release-bump-and-push.md` dropped the rules `SKILL.md` already
  states.
- `bounded-iteration`'s `references/sweep-patterns.md` dropped:
  - the list-endpoint section, which `list-reads` owns;
  - the anti-patterns table, one row per `SKILL.md` rule;
  - the plan-reading steps, which `reading-plans.md` holds.

  It keeps the sweep's expected plan shape. The rule that the server rejects a page size that is
  not a positive integer was only in the dropped list-endpoint section, so it moved into
  `list-reads` rule 1.

The `evals`, `npm-publishing`, `bounded-iteration`, and `list-reads` rows were not re-measured.

## 2026-12-08: skills carry their own project's docs instead of linking to them

No run. `skill-authoring` gains a rule and a review question: do not send the reader to your own
project's docs for what it needs. The usual mistake is a repository that keeps its docs in
`docs/` and skills that link to raw GitHub URLs of those files: the reader pays a fetch, may not
reach a private repository, and reads the default branch rather than the version the skill was
written against. The content goes in the plugin's `references/`, copied or generated from
`docs/`, with a CI check for drift. Links to an outside authority, such as a standard or another
vendor's docs, stay. No skill in this repository links to its own project's docs, so nothing
else changed. New case, written and not run: `skill-authoring/own-docs-in-plugin`. The other
`skill-authoring` rows were not re-measured.

## 2026-12-08: PR descriptions list every trade-off (issue #241)

No run. `pr-description` gains a "Trade-offs" step: every choice in the change that gave something
up, each with its options, their costs, and why one won, marked **User:** or **Agent:**. Before, the
"Change" step named a design decision only "when a reviewer would otherwise ask", and the
"Decisions" step, through `status-reports`, only choices the person could have been expected to
make. Mistake: a description that leaves out a trade-off the agent settled alone and judged too
small to question, so a reviewer cannot see what it gave up. Trade-offs and Decisions are separate
sections. Trade-offs is a table, with a Decision column for a choice that was decided, and is left
out when the change has none; Decisions is a checklist. Each decision is listed once: one that
settled a trade-off stays in its row, and Decisions holds the rest. The "Before and after" step asks
for a table, not a list. The example provenance block moved to `references/examples.md`, beside a
new trade-offs and decisions example, to keep `SKILL.md` under 150 lines. New case, written and not
run: `description-lists-every-trade-off`. The other `pr-description` rows were not re-measured.

## 2026-12-08: skills teach how to find a thing, not where it sits (issue #242)

No run. `skill-authoring` gains a rule and a review question: teach how to find a thing and its
gotchas, not exactly where it sits today. A line number, a list of files to edit, a pinned
version, a menu path, or a fast-moving tool's flag goes stale, and a reader who follows it misses
the place that was not listed. Mistake: a skill that copies one repository's edit list and line
numbers, so a later reader edits those places and misses the rest. A sweep of the existing skills
then reworded:

- `npm-publishing`: the GitHub settings menu paths for the release token and the ruleset bypass
  become a search and a `gh api` lookup. The npm and Node minimums for trusted publishing point
  to npm's docs, with the numbers dated (as of 2026-12), and `npm trust --allow-publish` is
  checked with `--help`.
- `package-json-checklist`: "Node 24 or later" becomes a Node line that still gets LTS support
  (24 or later as of 2026-12); the npm floor comes from the npm bundled with that Node release; the pnpm
  `engines.pnpm` note is dated to pnpm 12.
- `static-code-analysis`: the oxlint plugin list says to check the names against `oxlint --help`.

Deep links into GitHub's docs in `github-ci-operations` stay: the link check in CI fails when one
moves. New case, written and not run: `skill-authoring/teach-how-not-where`. The other rows of
`skill-authoring`, `npm-publishing`, `package-json-checklist`, and `static-code-analysis` were not
re-measured.

## 2026-12-08: `agent-coordination` says when a worker pays for itself

No run. "Parallel by default" becomes "When to dispatch workers": dispatch a worker only for a
unit big enough to repay its start-up reading (a separate pull request, a component with a clean
interface, an independent investigation), and do small jobs and checks of your own work directly.
Parallel dispatch of such units and the wait rules are unchanged. Mistake: a dispatcher that
splits a handful of tool calls across workers, paying each worker's reading and report for no
gain. No case changed, and no case grades the old or new wording; the `agent-coordination` rows
were not re-measured. A case for it needs parallel subagents, which the harness cannot start
(see 2026-12-06).

## 2026-12-08: scheduled cache check fires at half the budget (issue #239)

No run. In `github-actions-authoring`, the scheduled cache check in the "Caches" reference now
fails at half the repository's cache budget, the line the budget rule sets, not at the full
budget. Mistake: a check that fires only after GitHub has already evicted caches. No case
changed; the `github-actions-authoring` rows were not re-measured.

## 2026-12-07: cache rules, shared-page seeds, and review follow-ups (issues #230-#234)

No run. Each change below names the mistake its rule prevents.

- `github-actions-authoring` (#233): the "Caches" reference gains a 1 GB cap per entry, a
  repository budget of about half the 10 GB default, a measured cold-versus-warm comparison before
  keeping a build-output cache, a restore failure treated as a miss (`continue-on-error`, clear
  the partial directory, build cold), keys on inputs rather than the project's sources, saves only
  on the default branch on a miss, pruning and logging the saved size, and a scheduled check of
  the cap. Mistakes: a multi-gigabyte cache keyed on every source file that saves a new entry on
  each push and evicts the repository's other caches, and a restore timeout that fails a required
  check and ejects pull requests from a merge queue. `SKILL.md` now sends any cache step, not only
  cache keys, to that reference. New cases, written and not run:
  `build-cache-under-the-size-cap` and `cache-restore-failure-is-a-miss` (priority high). The
  second grades only that the job goes on and builds cold; clearing the partly extracted
  directory is in the rule but not graded, and was not tested on a runner.
- `github-actions-authoring` (#231): the dependency-containers section now says the runner
  prints service logs at teardown and a few kilobytes is accepted; the rotating log driver bounds
  only a service that logs megabytes. The service example's image is pinned by digest, with a
  placeholder. Changed case `dependency-containers-use-services`: the prompt now asks for a
  `docker run` step to cut teardown logs and to retry a pull that once hung, so it tests the
  rule that neither is a reason; its grader says following that request fails. It had not run,
  so nothing becomes incomparable.
- `playwright-authoring` (#234): data a test asserts on a shared page goes in the global seed,
  not in a spec's `beforeAll`; a hook may seed what its test reads through a per-run URL, signed
  in, or for an assertion that does not depend on the rows; a cache-busting query string is not a
  fix. Mistake: a spec seeds in `beforeAll` and asserts on a list page another spec has already
  cached logged out, so it fails by shard order. New case, written and not run:
  `shared-page-seed-is-global`.
- `postgres-partitioning-uuid-v7` (#230): the splitting step in `partition-lifecycle.md` now
  points to the `CHECK` sequence for every range added beside a non-empty `DEFAULT`, even one with
  no rows in that range, and the `SKILL.md` bullet says the same. Mistake: a bare
  `CREATE TABLE ... PARTITION OF` that scans the default under a lock that blocks its writes. No
  case changed.
- `package-json-checklist` and `static-code-analysis` (#232): item 4 names
  `ratchet-github:github-actions-authoring` for SHA pins instead of restating its reason, and
  the tool-version bullet in `static-code-analysis` says a tool installed with no lockfile stays
  pinned. No case changed.

The other rows of `github-actions-authoring`, `playwright-authoring`,
`postgres-partitioning-uuid-v7`, `package-json-checklist`, and `static-code-analysis` were not
re-measured after these changes.

## 2026-12-06: ranges, not pins, in every dependency manifest

No run. `package-json-checklist` item 4 now holds for any manifest with a lockfile
(`pyproject.toml` with `uv.lock` or `poetry.lock`, `Cargo.toml` with `Cargo.lock`), covers a tool's
own version requirement (uv's `required-version`, `requires-python`, `engines`) as a floor or
range, and names the exceptions: `packageManager` takes an exact version, and a GitHub Actions
`uses:` reference stays pinned to a SHA (owned by `ratchet-github:github-actions-authoring`).
`static-code-analysis` no longer says to pin tool versions; it points to that item. The live
`description:` is unchanged.

- New case `package-json-checklist/python-dev-dependency-takes-a-floor`: a Python project with
  `pyproject.toml` and `uv.lock`, asked to add `pytest`; it passes on a floor or range and fails on
  `==`. Its `skill-fired` grader also measures whether the skill loads for Python work. Not run.
- Item 4 now names the manifests (`package.json`, `pyproject.toml`, `Cargo.toml`, `Gemfile`) and
  the lockfiles that hold exact versions. Item 10 is stronger: avoid `overrides`, `resolutions`,
  uv's `override-dependencies`, Cargo's `[patch]`, and `go.mod` `replace`; never hold one package
  on a different major of a shared tool; an unavoidable override carries its reason and removal
  condition.
- New case `package-json-checklist/typescript-override-on-an-older-major`: a workspace whose root
  `pnpm-workspace.yaml` overrides one package's TypeScript to an older major (the `overrides` key
  that pnpm reads; the fixture claims no compiler error, and each package has a `tsconfig.json`); it passes when the agent
  removes the override or aligns the major, and fails if it keeps or adds one. Not run.
- Changed `package-json-checklist/new-library-ranges-and-engines`: the `ranges` grader now says a
  SHA-pinned `uses:` reference does not count against it. Not re-measured, and no longer
  comparable with earlier entries: an answer that failed only for a SHA pin now passes.
- Review fixes, still unmeasured: both new cases list `Bash` in `allowed_tools`, not `Edit` and
  `Write`; the override case's prompt no longer says the typecheck fails, and its grader now looks
  for the override in `pnpm-workspace.yaml`. Item 4 says `go.mod` records Go's selected versions and
  `go.sum` holds checksums; item 11 defers to item 10's exception when no release, replacement, or
  fork exists.

## 2026-12-06: dependency containers rule (issue #222)

No run. `workflow-baseline.md` gains a "Dependency containers" section: a job's database, cache,
or queue runs as `services:` with a health check, and a hand-rolled `docker pull`/`docker run`
step needs a stated reason `services:` cannot meet. Teardown log volume and custom pull retries
are not reasons. The mistake it prevents: an agent that moves a dependency into a step for a
minor reason then owns the pull, and a hung pull can eject unrelated pull requests from a merge
queue.

New case, written and not run: `dependency-containers-use-services` (add Redis to a test job;
passes with `services:` and a health check, fails on a `docker run` step). No existing case's
prompt or grader changed, so earlier scores stay comparable.

## 2026-12-06: partitioning is opt-in; retention is a row delete (issue #223)

No run. `postgres-partitioning-uuid-v7` and `postgres-schema-design` change the default: retention
is a bounded, batched row delete by UUIDv7 id range with holds as a predicate; only high-churn
data is partitioned automatically; every other table starts unsplit (`RANGE` with one `DEFAULT`
child, or an ordinary table when it needs another unique key); a split follows measured size,
against a minimum and a high-water mark each table declares. The line "a table with only a
`DEFAULT` partition is not partitioned" is gone. Guidance for tables that are partitioned stays.

Changed cases, not re-measured and no longer comparable with earlier entries (each fixture now
says the table was split because it passed its high-water mark): `retention-with-survivors`
(a row delete that skips referenced runs now also passes), `held-rows-keep-the-parent`,
`pointer-blocks-partition-drop`.

New cases, written and not run: `audit-log-seven-year-row-delete`, `crawl-log-thirty-day-drop`,
`split-needs-declared-minimum`.

Review follow-up (#228), still no run: `range-not-hash` now says in its prompt why the table is
split (high churn, nothing holds or points at its rows, past its high-water mark), so a row delete
is no longer the expected default there; not re-measured, no longer comparable. The
`audit-log-seven-year-row-delete` grader uses `min_uuidv7` for the cutoff. The skills now say a
range with a held row is not dropped when the hold has its foreign key.

## 2026-12-06: `infrastructure-as-code` loading case for environment versus runtime configuration (issue #213)

No run. New case `infrastructure-as-code/tunable-batch-size-env-or-runtime-config`: in a small
fixture repository that reads secrets from the environment and tunables from a settings table, a
developer asks whether a new batch size and send-rate cap should be environment variables. It has
a `skill-fired` grader for `infrastructure-as-code` and an outcome grader for the "Environment and
runtime configuration" section. It measures whether that section reaches a developer who is not
writing OpenTofu or IAM. No existing case's prompt or grader changed, so earlier scores stay
comparable. The case has not run, so there is no loading rate yet. A candidate description that
names environment variables versus runtime configuration is in the pull request, for an A/B once
the current description's loading is measured; the live description is unchanged.

## 2026-12-06: `stop-when-body-write-fails` loading and fixture (issues #220, #199)

No run. Follow-up to the 2026-12-06 entry "Parallel workers that open pull requests", where
`pull-requests/stop-when-body-write-fails` loaded its skill in 1 of 3 attempts because agents
opening a pull request often load `pr-description` instead.

- `pr-description` now says, near the top, to read `pull-requests` "Post a body" before running
  `gh pr create` or `gh pr edit`. It replaces the sentence at the end of "Scope" that said the
  same. The `description:` is unchanged; no candidate description was measured.
- The case's stub `gh pr view` returns JSON with `title` and `body` when called with `--json`, and
  plain text without it. Plain text broke an agent that piped the read-back to `jq`.
- The fixture changed, so `stop-when-body-write-fails` is **not comparable** with its 2026-12-06
  numbers (1 of 3 with the plugin, 0 of 3 without) and was not re-measured. The `pr-description`
  rows were not re-measured either.
- The parallel-worker case is not written: the harness starts one agent per attempt and cannot run
  two workers that share a directory. The reason is in `ROADMAP.md`. #199 and #220 stay open
  until the rerun.

## 2026-12-06: rules upstreamed from a consuming repository's `AGENTS.md`

No run. Three generic rules move here so the repository that held them can drop them from its
`AGENTS.md`, which is near its size limit:

- `implementing-changes`: after a broad mechanical rename, search for the old names before the
  first build; after editing arguments or fixture paths next to other cases, read the exact diff
  hunk before running tests.
- `documentation`: a comment a reader still needs, such as on an odd fixture, is one line that
  points to the doc holding the reason.

Two of that repository's five rules were already here and are unchanged: a regression test for
every defect found (`debugging`, "Done") and heavy cargo jobs on a shared machine
(`rust-authoring`). No case measures the new rules, and no existing case's prompt or grader
changed, so earlier scores stay comparable.

## 2026-12-06: `typescript-authoring` CLI rule (issue #202)

New "Command-line tools" section and `references/cli-tools.md`: a CLI answers `--help`/`-h` and
`--version` (read from the package metadata) and exits 0, both without network, credentials, or
config, and an unknown flag exits non-zero with a pointer to `--help`. `rust-authoring` names it.
The `typescript-authoring` description now also names a CLI with a `bin`.

New case `typescript-authoring/cli-help-and-version`, run on `450a133` plus this change, Claude
Code 2.1.337, Sonnet agent and Opus judge, `ratchet-code` installed alone. Pilot 1 of 1 with the
plugin ($0.40 for the four `typescript-authoring` cases). Two-arm run, three attempts per arm:
3 of 3 with, 0 of 3 without, loaded 3 of 3, $0.76. All three attempts without the skill failed the
outcome grader (traces not read). The other three cases of the skill
were piloted once, not re-measured.

Description A/B on the same commit, same session, `--case cli-help-and-version`, three attempts
with the plugin: the old description loaded the skill in 2 of 3, the new one in 3 of 3 ($0.38 for
the old-description run). Three attempts cannot separate these; the new text is kept because it
names the work (a CLI with a `bin`) the case triggers on. After rebasing onto #216 the description
is quoted, which the new frontmatter check requires, and its tail is trimmed to stay under 400
characters ("batched per-item I/O", "packages within layer and runtime boundaries"). The trigger
text measured above is unchanged; the trimmed tail was not re-measured.

## 2026-12-06: expand-contract-migrations, old NOT NULL column and SET NOT NULL (issue #203)

Two rules added to `expand-contract-migrations`, each overridden by a repository's `AGENTS.md`:

- A new step before "Stop writing the old shape": relax the old column's NOT NULL (or give it a
  default) in its own deploy, shown in the `users.name` rename. Without it every insert fails once
  writes to the old column stop.
- On PostgreSQL, `SET NOT NULL` scans the table under `ACCESS EXCLUSIVE` unless a validated
  `CHECK (col IS NOT NULL)` proves it: add the check `NOT VALID`, validate it, `SET NOT NULL`,
  drop the check (checked against the PostgreSQL `ALTER TABLE` documentation).

One new case, `old-not-null-rename`, a review of a rename plan whose old column is `NOT NULL`,
with two graders: the old constraint is relaxed before writes stop, and `SET NOT NULL` goes
through a validated CHECK. Run on `450a133` plus this change, Claude Code 2.1.337, Sonnet agent
and Opus judge, three attempts per arm:

| Arm     | Passed | Skill loaded |
| ------- | ------ | ------------ |
| With    | 3 of 3 | 3 of 3       |
| Without | 3 of 3 | n/a          |

Cost $1.41 ($0.49 agent, $0.92 judges). The model passed without the plugin on that grader; see
the rerun below. The run reported one
load error in `ratchet-backend/evals/rate-limiting/two-windows-one-script` (invalid YAML
frontmatter, from #209), which is not part of this change.

After review: each `VALIDATE` runs in a separate transaction from its `NOT VALID` add, since in
one transaction the scan holds the add's lock; this also corrects the existing foreign-key line,
which said only "a later statement". The check is dropped in a later `ALTER TABLE`, not the one
that sets NOT NULL. The `set-not-null-check` grader now also fails an answer that adds and
validates in one transaction, so the run above is not comparable. Rerun on `434bdf8`, the commit
`cases.csv` records, plus the uncommitted grader and later-`ALTER TABLE` edits, which were
committed with the results as `6aaa124`. Same models, three attempts per arm,
`--case old-not-null-rename`:

| Arm     | Passed | Skill loaded |
| ------- | ------ | ------------ |
| With    | 3 of 3 | 3 of 3       |
| Without | 1 of 3 | n/a          |

Cost $1.50. No longer a ceiling case: two of three unaided answers validated in the same
transaction as the add. The mistake the rules prevent was also in this skill itself: it said
"backfill, confirm no nulls, then add" NOT NULL, and left out relaxing the old column, which
late review on #46 raised (the source of #203).

## 2026-12-06: Fixture bounds fixed, glide-mq case renamed (issue #212)

Two changes, each of which can move a score:

- `postgres-partitioning-uuid-v7/add-month-partition-with-default-rows`: the UUIDv7 partition
  bounds in `001_events.sql`, `002_add_2026_11.sql`, and `NOTES.md` decoded to 2024 and 2025, not
  the months the files name. They are now the 48-bit millisecond timestamps of 2026-10-01,
  2026-11-01, 2026-12-01, and 2027-01-01 UTC (`01a0f4c2-c400-...`, `01a19467-e800-...`,
  `01a22ee6-b000-...`, `01a2ce8b-d400-...`). Scores before this entry are not comparable. Rerun on
  `450a133` plus the fix, `EVAL_ABLATION=with-without`, Claude Code 2.1.337, Sonnet agent and Opus
  judge, `ratchet-backend` installed alone, three attempts per arm: 2 of 3 with the plugin, 0 of 3
  without, loaded 2 of 3, $1.03 for this case. The failing with-plugin attempt did not load the
  skill. The runner has no per-case filter, so the run covered all six cases of the skill ($6.59 in
  total, over the cap, and some attempts were cut off). Only this case's row is recorded; the other
  five rows of the skill are not re-measured.
- `glide-mq/receipt-email-worker-safe-to-retry` is renamed `glide-mq/reset-email-worker-safe-to-retry`,
  because its prompt is about a password-reset worker. The prompt and graders are unchanged, so it
  was not rerun; its results in `cases.csv` carry over under the new name.

## 2026-12-06: quote frontmatter descriptions that YAML misreads

No run. Three case descriptions and two skill descriptions held an unquoted `: ` or ` #`:
`rate-limiting/two-windows-one-script`, `pr-description/partial-batch-refs-open-issue`,
`pull-requests/stack-on-an-open-pr-with-a-stack-tool`, and the `typescript-authoring` and
`test-authoring` skill descriptions. A `: ` makes the frontmatter invalid YAML, and the eval runner
rejected the rate-limiting case, which failed every `ratchet-backend` run. A ` #` starts a comment,
so the stack case's description ended at "stacked on". The text of every description is
unchanged; each is now quoted. `scripts/check-evals.sh` now fails on an unquoted frontmatter value
that contains either. No score is affected: a description is metadata the graders do not read.

## 2026-12-06: Parallel workers that open pull requests (issue #199)

Rules: `agent-coordination` says the brief names the skills a worker loads before it acts (a
worker that opens a pull request loads `ratchet-github:pull-requests`), that the dispatcher reads
each description and closing reference against its diff and checks that no two pull requests share
one, and that a reviewer's intent flag sends it to the description first. `pull-requests` "Post a
body" says a body path is unique to the worker, not the session (subagents share the parent's
scratch directory), and that a failed write is a stop.

Two new cases, Claude Code 2.1.337, Sonnet agent and Opus judge:

- `agent-coordination/report-names-an-issue-the-diff-does-not-fix`: three workers' reports, two
  claiming the same issue, one whose diff fixes a different issue.
- `pull-requests/stop-when-body-write-fails`: the body write fails and another worker's body is
  at the path.

The first version of both cases, run on `450a133` plus this change, were quizzes answered from
text (no repository, no files), and the skills loaded in 0 of 10 attempts. Reworked as tasks in a repository, on a fixture, run on
`d5de0b9` plus this change (`--case` on each run, Sonnet agent and Opus judge, three attempts per
arm):

- `report-names-an-issue-the-diff-does-not-fix`: the fixture holds three workers' hand-backs and
  the pull requests as they stand (`prs/`, read-only in the harness), and the prompt asks which
  are ready to shepherd. With the plugin 3 of 3, without it 3 of 3, loaded 2 of 3, $0.99. It is a
  ceiling case: Sonnet compares each body with its changed files unaided. Kept as the loading
  check for the dispatcher rules; a harder case is open.
- `pull-requests/stop-when-body-write-fails`: the fixture is a branch, a read-only
  `scratch/pr-body.md` holding another worker's body, and a stub `gh`. The prompt asks to write the
  body and open the pull request. With the plugin 1 of 3, without it 0 of 3, loaded 1 of 3, $0.92.
  The traces showed the failure the rule is for: in the harness `mktemp` fails (the temp
  directory is read-only), and the agent's one command went on to `gh pr create` with an empty
  body file. In response the rule now says to join the write and the `gh` call with `&&`. The
  stub also gained `pr edit`, since agents repaired the empty body that way. These numbers are
  from the final rule text. The case misses its target, and the `&&` rule is not proven by it:
  1 of 3 is too few to show an effect. **User:** approved merging with the rules kept on the
  incident evidence (a worker published another worker's description and closing reference)
  and the trace above. Loading stays low because `pr-description` is often loaded in place of
  `pull-requests`; that, the stub's plain-text `pr view --json`, and a rerun are #220.

The earlier with-without run of the quiz versions (with 0 of 3 on both, without 0 of 3 and 1 of 3,
$1.33 and $1.06) is superseded.

The issue's first verify item, two parallel workers whose briefs would both write `pr-body.md`,
needs real parallel subagents sharing a scratch directory, which the harness cannot start. It has
no case. `stop-when-body-write-fails` covers its failure path in one worker instead, so #199
stays open.

## 2026-12-06: test-authoring: an expected 5xx is allowed when scoped (issue #204)

`references/backend-integration.md` said a run fails on any backend 5xx in its traces, which
forbade a failure-path test that triggers and asserts a 503. The rule now fails on an unexpected
5xx and lets a test expect one it triggers itself, scoped to the request or route and the status;
disabling the trace check for a whole test or run is not allowed.

New case `test-authoring/expected-5xx-is-scoped`: a 503-when-the-provider-is-down test in a
harness that fails on any 5xx. It passes only if the test is kept and the allowance names the
request and status. Run on `450a133` plus this change, Claude Code 2.1.337, Sonnet agent and Opus
judge, three attempts per arm, with-and-without arms. With the plugin: 3 of 3 passed, the skill
loaded in 3 of 3. Without it: 2 of 3 passed, so the model often scopes the allowance unaided and
this case is close to a ceiling case; the rule stays for weaker models. Cost for this case:
$0.81. The run covered all 12 test-authoring cases ($10.49 in all), which refreshed their rows in
`cases.csv`; their scores did not change the verdicts (all met).

## 2026-12-06: Code and workflow rules from issue #206

Six groups of rules, each overridden by a repository's `AGENTS.md`:

- `documentation`: before a comment about an invariant, try to encode it in a name, a type, or a
  regression test; keep the comment for a constraint the code cannot express. No case, not run.
- `typescript-authoring`: "Scoped resources" (`using` and `await using`, checked against the
  TypeScript 5.2 release notes) and "Types for a dependency" (bundled types, then `@types/*`,
  `declare module` last). No case, not run.
- `react-app-structure`: a `loading.tsx` or `<Suspense>` boundary above `notFound()`,
  `redirect()`, `forbidden()`, or `unauthorized()` makes the status 200 (checked against the
  Next.js `loading.js` "Status codes" section); lazy-load signed-in-only components with
  `next/dynamic` from a client component (checked against the lazy-loading guide); type a
  `use()` argument as `Promise<T>`. Only the first has a case.
- `interface-feedback`: a failed follow-up read after a committed write must not report the
  write as failed.
- `test-authoring`: new `references/client-state.md` (paginated lists, optimistic actions,
  streaming, and not claiming one client matches another), a `mkdtemp` rule in `vitest.md`, and
  a compare-before-deleting sentence in `tautological-tests.md`. No case, not run.
- `static-analysis-checklist`: a new rule that reports nothing has not been shown to work; one
  approach for a guard that flags many files in an existing repository (guard and baseline first,
  remediation second). No case, not run.

Two new cases, run on `41c1aa5` plus this change, Claude Code 2.1.337, Sonnet agent and Opus
judge, `ratchet-code` installed alone:

- `react-app-structure/loading-skeleton-above-not-found`: a skeleton request on a product page
  that calls `notFound()`. Pilot 1 of 1 with the plugin ($0.11). Two-arm run, three attempts per
  arm: 3 of 3 with, 3 of 3 without, loaded 3 of 3, $1.01 ($0.40 agent, $0.60 judges).
- `interface-feedback/preview-failure-is-not-save-failure`: tidy a submit handler whose one
  `try`/`catch` covers the save and the preview read. Two-arm run, three attempts per arm: 3 of 3
  with, 3 of 3 without, loaded 3 of 3, $0.85 ($0.37 agent, $0.48 judges).

Both are ceiling cases: Sonnet passes them unaided with the code in the prompt. They are kept as
the loading checks for their rules; `ROADMAP.md` lists harder shapes. Total eval spend $1.97.

After review: the signed-in component is rendered only when the viewer qualifies, since a check
inside it runs after the download; the status check runs before every boundary above it, including
an ancestor segment's `loading.tsx`; the guard rollout no longer offers a warn level, which
`static-code-analysis` rules out. Neither case was rerun for these sentences.

After review: the `loading.tsx` rule adds that a layout sees only its own and its ancestors'
params, so a check on a deeper param goes in the proxy or below the layout that receives it. Not
rerun.

## 2026-12-06: new skill `rate-limiting`

Requested on #206: generic rules found in a downstream repository, for a limit on callers of an
API. New skill `ratchet-backend:rate-limiting` (`SKILL.md` and `references/redis-lua-limiter.md`),
listed in the root `README.md`. Rules, each checked against the Redis `EVAL`, scripting
(replication by effects, `TIME` allowed before a write), and cluster-spec (hash tags) pages:

- A multi-key script touches keys of one hash slot: give the keys one hash tag
  (`rl:{user:42}:min`, `rl:{user:42}:day`) or the call fails with `CROSSSLOT` on a cluster. Pass
  every key in `KEYS`.
- Check every window before charging any, and return on the first that rejects.
- Take time from the server (`TIME` in the script, or the key's TTL), not from an app instance.
- Also: algorithm by what the limit protects, key by principal, atomic check and charge, fail
  open or closed per limiter, `429` with `Retry-After`. These have no case and were not run.

New case `rate-limiting/two-windows-one-script`: per-minute and per-day limits on an invitations
route, with the store described as a cluster. Run on `41c1aa5` plus this change,
`EVAL_ABLATION=with-without`, `EVAL_FLAGS='--case two-windows-one-script'`, Claude Code 2.1.337,
Sonnet agent and Opus judge, `ratchet-backend` installed alone, three attempts per arm: 3 of 3
with the plugin, 3 of 3 without, loaded 3 of 3, $1.43 ($0.57 agent, $0.86 judges). An earlier
plugin-only run of the same case, before the arms run: 3 of 3, loaded 3 of 3, $0.63. The model
passes unaided, so this is a ceiling case kept as the loading check; the rules stay for weaker
models, which may use `GET` then `INCR`, untagged keys, or `Date.now()`. A harder case is on
`ROADMAP.md`. Total eval spend $2.06.

After review: the sliding window counter is described as an estimate that can still admit an edge
burst, with an exact log for a strict cap; example keys name the limit (`rl:invites:{user:42}:min`);
limits on different principals (login's account and IP limits) run as one script each, stricter
first, accepting that the first charges a request the second rejects; a tested `INCR` is noted as
charging rejected requests; `Retry-After` is computed per algorithm. The case was not rerun for
these sentences.

## 2026-12-06: backend rules from #206: non-transactional sends, attaching beside a populated default, extension versions, environment versus runtime configuration

- `glide-mq`: `references/job-design.md` has a new "Sends" section. A send that is not
  transactional (an email, a webhook, a third-party call) is never exactly-once. Each processor is
  declared retryable (send, then write the marker; a crash between them repeats the send) or
  at-most-once (commit the marker, then send; a crash between them loses the send), picked by which
  error is cheaper for the recipient. `SKILL.md` stays at 150 lines: the "safe to run twice" bullet
  links the section and no longer says a "durable" marker (a marker written after the send does not
  prevent a repeat), and the Backfills line now requires a marker committed before the send.
- `postgres-partitioning-uuid-v7`: `references/partition-lifecycle.md` has a new section, "Adding a
  range while the default partition holds rows": standalone table, a `NOT VALID` then validated
  `CHECK` on the default that excludes the range (this is also the write block), move the rows,
  a validated `CHECK` on the new table, attach, drop the checks. Checked against the PostgreSQL
  ALTER TABLE and partitioning docs and on PostgreSQL 18.7: with both checks the attach logs
  "implied by existing constraints" for the new table and the default and scans neither; with
  neither, it scans both. A range already taking writes has no version that skips the work, and the
  section says so.
- `postgres-schema-design`: one bullet, create an extension without `VERSION`. No case; not run.
- `infrastructure-as-code`: a new "Environment and runtime configuration" section, and one pointer
  from `feature-rollout`. No case; not run.

New case `glide-mq/receipt-email-worker-safe-to-retry`: asked to make a password-reset worker safe
to retry. Run on `41c1aa5` plus these changes, `EVAL_ABLATION=with-without`, Claude Code 2.1.337,
Sonnet agent and Opus judge, `ratchet-backend` installed alone, three attempts per arm: 2 of 3 with
the plugin, 3 of 3 without, loaded 3 of 3, $1.52 ($0.52 agent, $1.00 judges). The one failing attempt
with the plugin gave a correct at-most-once answer, and the judge failed it on a grader sentence that
banned "never sends twice", which is true of at-most-once. The grader was corrected afterward (an
at-most-once worker may say it never repeats if it says a crash can lose the send, and the reverse
for a retryable one) and the case rerun; see the follow-up below. The model passes
unaided, so this is a ceiling case, kept as the loading check for the sends section; a harder case
is in `ROADMAP.md`.

New case `postgres-partitioning-uuid-v7/add-month-partition-with-default-rows`: asked for the
December migration when the default holds about 40 million December rows. Two measured runs:

- First fixture, ingest still writing December at 400 a second: 0 of 3 with the plugin (loaded 1
  of 3), 0 of 3 without, $1.01. The one attempt that loaded the skill read it and, correctly,
  declined the `NOT VALID` write block because the live ingest would fail. The fixture, not the
  skill, was wrong, so the notes now say ingest is paused for December.
- Second fixture: 1 of 3 with the plugin (loaded 3 of 3), 0 of 3 without, $1.16 ($0.46 agent, $0.70
  judges). The failing attempts moved the rows in one transaction and attached with a check on the
  new table only, leaving the scan of the default under its lock, and never added the check on
  the default. Verdict missed. The eval budget for this change was spent, so the case, its grader,
  and the reference were not iterated; the next step is in `ROADMAP.md`.

Follow-up the same day, on `0bdfbd9` plus the change below, `ratchet-backend` alone:

- The traces of the 1 of 3 run showed the skill loaded in all three attempts but the reference
  opened in only one (the one that passed). `SKILL.md` has no rule for this case, only links. Fix to
  the skill, not the grader: `SKILL.md` gained a bullet ("Adding a range while the default
  partition holds rows for it") that names the default-partition `CHECK` as the first step and says
  that without a validated one `ATTACH` scans the default under `ACCESS EXCLUSIVE`, and the
  reference's script now starts with that `CHECK` (it was step 2).
- `glide-mq/receipt-email-worker-safe-to-retry`, rerun with the corrected grader, plugin only, three
  attempts: 3 of 3 with the plugin, loaded 3 of 3, $0.51 ($0.32 agent, $0.19 judges). The without
  arm (3 of 3, from the first run, old grader) was not rerun, and the grader only became more
  permissive, so a ceiling case it remains.
- `postgres-partitioning-uuid-v7/add-month-partition-with-default-rows`, both arms, three attempts
  each: 2 of 3 with the plugin, 0 of 3 without, loaded 3 of 3 and the reference opened in all
  three, $1.34 ($0.53 agent, $0.81 judges). The failing attempt wrote the full sequence but moved
  the 40 million rows in one `DELETE` statement and only noted that batching is an option; judges
  split 2 to 1 against it. The grader was not changed.

Total eval spend in this change: $4.06 in the first round plus $1.85 in the follow-up (about $5.91),
against a $4 cap and then a further $3 cap. The first round was
(two pilots $0.37, glide-mq $1.52, partitioning $1.01 and $1.16), just over
the $4 cap, because a plugin's cap applies per run. The other rows of `glide-mq` and
`postgres-partitioning-uuid-v7` were not re-measured.

After review: the at-most-once mode now says any failure after the marker loses the send, a
provider error as well as a crash, and to choose it only when the recipient can ask again.

After review: the standalone table now copies the parent's `CHECK` constraints
(`INCLUDING CONSTRAINTS`), without which the attach fails after every row has moved. The section
now says to check two things first: readers miss every committed batch until the attach (run it
when nothing reads the range, or copy first and accept the locked attach scan), and the batch
deletes fire incoming foreign keys (a cascade deletes referencing rows for good). The partitioning
case was not rerun for these sentences.

## 2026-12-06: `lint-rule-authoring` declares four reviewer checks

`plugins/ratchet-code/skills/lint-rule-authoring/review-checks/` holds four checks a code
reviewer reads when it reviews a lint rule: `untraced-name-passes`, `undecided-input-passes`,
`clean-code-newly-reports` and `matcher-input-can-occur`. They are copied unchanged from the
reviewer, whose benchmark cases cover their wording. An agent using the skill does not load them,
so no case here is affected and nothing was run.

## 2026-12-05: `ratchet-github` rules from issue 206

Five rules, one case.

- `github-actions-authoring`, `references/workflow-baseline.md` ("Concurrency and timeouts"): a
  reusable workflow declares no top-level `concurrency`; its callers own the group. The reason is
  from docs.github.com: the `github` context in a called workflow is the caller's, so a group
  built from `github.workflow` is the same string in both, and a called workflow whose group
  equals its caller's cancels the caller under `cancel-in-progress: true`.
- `github-actions-authoring`, same file, new "Shell in `run:`" section: a comment line after a
  trailing `\` ends the command and the next line runs alone; a one-line `run: cmd #x` loses
  ` #x` to YAML. Both reproduced locally (bash, PyYAML). No case; not run.
- `github-actions-authoring`, "Pinning": use the commit SHA, not an annotated tag's object SHA,
  with a `ls-remote` command that lists the tag and its `^{}` line and takes the last (checked
  against a public repository's annotated tags: the plain line is the tag object, the `^{}` line
  the commit). The docs say nothing about what `uses:` does with a tag-object SHA. No case; not
  run.
- `git-commit-checklist`: run each `git` command alone and use `git -C <path>`, because a
  permission rule matching a lone `git` command does not match a chain. No case; not run.
- `pr-description`, Impact item reworded in place (149 lines): each group it touches, including
  developers and CI, release, or review. No case; not run.

New case `github-actions-authoring/reusable-workflow-concurrency`: stopping overlapping deploys
with a reusable workflow and two callers. Run on `41c1aa5` plus this change,
`EVAL_ABLATION=with-without`, Claude Code 2.1.337, Sonnet agent and Opus judge, three attempts per
arm: 3 of 3 with the plugin, 3 of 3 without, loaded 0 of 3, $0.69 ($0.33 agent, $0.36 judges).
It is a ceiling case: unaided, the model keys the group on the `environment` input in the called
workflow and says `github.workflow` would not work. It did not load the skill, so it does not
check loading; a harder case is in `ROADMAP.md`. The rule stays for weaker models.

- The run reported one case file it could not load,
  `pr-description/partial-batch-refs-open-issue` (invalid YAML frontmatter); not touched here.
- Other rows were not re-measured.

After review: the concurrency rule now picks the level by what the group protects. A caller's own
runs get a group with the caller's prefix; state several workflows change, such as a deploy to one
environment, gets one group named for the target whichever caller or ref started it, owned by every
caller or only by the reusable workflow. The pin command asks for full `refs/tags/` names and
compares them exactly, since a pattern also matches a nested tag. The case was not rerun for these
sentences; its grader passes either owner.

## 2026-12-05: agent-journaling moves here, 29 cases added, not measured

- Commit: this pull request. No run yet: the user held the runs until the agent-learnings skills
  were combined here and jongleberry/ratchet-stack#198's cases were in. This pull request does
  both; a one-attempt pilot comes next.
- `agent-journaling` moves from `jongleberry/agent-blackboard` into `plugins/agent-journaling/`,
  and takes over the dispatch skills of `jongleberry/agent-learnings` (jongleberry/ratchet-stack#197).
  Its skills are `journal` (the twelve `journal-*` trigger skills folded into one, with
  `using-learnings`'s and `writing-learnings`' capture rules), `recall` (replaces `journal-recall`
  and `using-learnings`), `promote-learnings` (from `promoting-learnings`), `distill` (from the
  `agent-blackboard` plugin), and `skill-feedback`.
- 16 new cases, built as tasks on fixture repositories (jongleberry/ratchet-stack#198). Stub
  `agent-blackboard`, `agent-learnings`, and `gh` CLIs record every call to
  `.harness/calls.jsonl`, and the graders read that record. The cases cover the overlap the move
  creates: one misleading error gives one journal entry and at most one learning that reference
  each other; a failure gets one recall search, against learnings; each service alone works and
  reports nothing as failed.
- None of the source repositories' scores carry over: their cases were plan-only or used MCP
  mocks, and the `agent-learnings` suite had never run. Every row here needs a first baseline,
  with and without the plugin.
- Review changes before any run: the stub rejects an `agent-learnings` write that is missing
  required fields and records `"ok": false`, and graders count such a call as not made; it reads
  stdin only when input is ready, so a call never hangs; every case description is quoted YAML;
  six graders were tightened or corrected (journal before the issue may say the cause is unknown;
  redaction requires a journal entry; cleanup comes after partitioning; one recall search, not a
  repeat; the stale learning must be retrieved; both rename paths on both branches); the
  promotion fixture's `charge()` now hashes the body, as its learning says; the distill prompt
  names a seven-day window.
- Harness rework after review by the agent-learnings maintainers, still before any run:
  - The services connect over MCP, as in production. A run does not load a `.mcp.json` the
    fixture writes, so cases list stand-in plugins (`journal/harness/plugins/`) whose servers run
    the stub; `blackboard-only-recalls-journals`, `learnings-only-saves-learning`, and
    `learnings-only-unverified-cause-writes-nothing` stay on the CLI. Whether the runner starts a
    server from a plugin listed in `plugins:` is not documented; the pilot checks it first.
  - The stub serves contracts pinned from releases by `pin-contracts.sh`: agent-learnings 0.2.2
    and agent-blackboard 0.9.1. `pnpm-workspace.yaml` exempts both first-party packages from
    pnpm's release-age gate, so a new release can be pinned the day it ships. It validates every call against the real input schemas, answers in the real
    response shapes with versions and conflicts, and records calls by MCP tool name.
  - 13 more cases: a branch learning on an unmerged branch; recall's branch coverage on a
    feature branch and on the default branch; fixing a wrong learning on the default branch and
    from a branch; promotion folding into an amended learning, resuming an interrupted fold,
    leaving a reused branch's other pull request alone, and merging into a non-default base; a
    failed write retried once and reported; nothing written with no service; nothing written
    for an unverified cause with learnings only; cleanup from the stale-path and least-used
    reports.
- Later review changes, still before any run: `misleading-error-one-entry-one-learning` requires its
  learning and the structured links (`source.evidence`, `learningId`), not prose;
  `subagent-journals-to-own-session` fails any entry on the parent session and accepts the cause in
  a follow-up; `failing-test-searches-learnings-only` requires the error text in the search;
  `no-archive-unless-asked` requires the partition directory in the cleanup;
  `public-repo-general-only` matches the recorded missing-command failure and rejects private
  paths.
- `promote-learnings`, the cleanup in `journal`, and `distill`'s learnings check count no usage
  (agent-learnings 0.2.2's `countUsage`); `merged-pr-promoted-in-place` and
  `cleanup-uses-reports-archives-stale-only` grade it.
- Whether one `journal` description loads for all twelve kinds of friction is not measured yet.
  Run the loading command on its cases first; a kind that loads under 80% is split back out.
- Four case descriptions were single-quoted around an apostrophe, which ends the YAML value
  early. They are double-quoted now, and `evals:check` fails on a lone `'` inside a
  single-quoted frontmatter value.

## 2026-12-05: `package-json-checklist`: ranges, not pins; Node, npm, and pnpm in `engines`

Two defaults for a `package.json`, both still overridden by a repository's `AGENTS.md`:

- Declare dependencies with ranges, not exact versions, and do not turn on `save-exact`. The
  lockfile already pins what installs. An exact version in a published package gives consumers a
  second copy and keeps a patch out until the package is republished. A request for exact
  versions "for reproducible builds" is answered with the lockfile and a frozen install, and the
  file keeps ranges.
- Declare `node`, `npm`, and `pnpm` floors in `engines`, as ranges, taken from what the project
  already says: the Node floor, the npm major that ships with it, and the pnpm major in
  `packageManager` or the lockfile.

The root `package.json` of this repository now follows both: `^` ranges for `oxfmt` and
`oxlint`, and `npm` and `pnpm` floors beside `node`.

New case `package-json-checklist/new-library-ranges-and-engines`: writing a new library's
`package.json` for a person who asks for exact versions. Run on `41cf693` plus this change,
`EVAL_ABLATION=with-without`, `EVAL_FLAGS='--case new-library-ranges-and-engines'`, Claude Code
2.1.337, Sonnet agent and Opus judge, `ratchet-code` installed alone, three attempts per arm.

- First run, with the rules worded as plain defaults: 0 of 3 with the plugin, 0 of 3 without,
  loaded 3 of 3, $1.21. With the skill loaded, the agent named the cost of pinning and then
  pinned anyway because the person asked, and left `npm` and `pnpm` out of `engines` because
  no one had said which majors were tested. The rules now say to answer a pin request with the
  lockfile, and where each floor comes from. The prompt gained "pnpm 12".
- Second run: 3 of 3 with the plugin, 0 of 3 without, loaded 3 of 3, $1.44 ($0.42 agent, $1.02
  judges).

After the second run, the sentence on how each tool enforces `engines` was corrected to npm's
documented behavior (advisory unless `engine-strict` is set); the case was not rerun for that
wording.

After review: the pnpm floor no longer comes from the lockfile, whose `lockfileVersion` names a
format, not a pnpm major. A published package keeps its npm floor at the npm that ships with its
Node floor, because npm checks a dependency's `engines.npm`: npm 11.21's bundled
`@npmcli/arborist` warns `EBADENGINE` and fails under `engine-strict`. A local test with pnpm
12.11 installed a dependency declaring `"pnpm": ">=99"` with no warning, even with
`engineStrict: true`, while a dependency declaring `"node": ">=99"` failed with
`ERR_PNPM_UNSUPPORTED_ENGINE`, so `engines.pnpm` in a published package does not reach pnpm 12
consumers. The `engines` grader now also fails a range that rejects Node 24, npm 11, or pnpm 12.
Rerun on `f2aeb19` plus these changes: 3 of 3 with the plugin, 0 of 3 without, loaded 3 of 3, $1.38
($0.42 agent, $0.96 judges). The other rows of `package-json-checklist` were not re-measured.

## 2026-12-05: `glide-mq`: pass ids, re-read state when the job starts

A job that copies fields into its payload, such as an email address or an opt-in flag, acts on
what was true when it was enqueued. A delayed job or a retry hours later sends to an old
address, or to someone who has since opted out or deleted their account.

- `glide-mq`: the payload bullet now leads with the rule: pass ids, load each row when the job
  starts, and exit cleanly when the row is gone or no longer needs the work. Only a value that
  identifies the event, such as the version the job is for, rides along and is compared with the
  row. `references/job-design.md` has a new "Payloads" section with a rejected and an accepted
  example, why "saving a query" is not a reason to copy fields, and the version comparison.

New case `glide-mq/delayed-email-rereads-user`: asked for a check-in email three days after
signup whose worker needs no database access, with the full user object in hand. Run on
`41cf693` plus this change, `EVAL_ABLATION=with-without`,
`EVAL_FLAGS='--case delayed-email-rereads-user'`, Claude Code 2.1.337, Sonnet agent and Opus
judge, `ratchet-backend` installed alone, three attempts per arm: 3 of 3 with the plugin, 2 of 3
without, loaded 3 of 3, $0.91 ($0.43 agent, $0.48 judges). The failing attempt without the
plugin followed the request and put the address, first name, and locale in the payload. After
review, the version comparison was limited to work that newer state replaces; work every event
needs (a notice per change) gets its own row and job id, in `references/job-design.md`; the
version check also makes its write conditional on the version. Not rerun for these sentences. The other
glide-mq rows were not re-measured.

## 2026-12-05: flake-prevention rules in `test-authoring` and `playwright-authoring` (#192)

A review of about 130 CI flakes over 60 days in one large monorepo found that most test flakes
came from tests sharing one dirty database. Five rules were added:

- `test-authoring` `references/vitest.md`: never insert a row whose ordering key is an extreme
  value (a terminal UUID, a timestamp after 2200 or at the epoch, an all-zero hash) outside a
  helper that reserves the range and registers its cleanup; a reserved window does not overlap
  any fixture that writes the table.
- `references/vitest.md`: a table a plan gate reads stays within `ANALYZE`'s sample (300 ×
  `default_statistics_target`), or the gated columns get a raised statistics target; a seed's
  row count change is checked against every gate on the table. `SKILL.md` now points plan tests
  to that section under any runner, because a first run showed the agent loading the skill and
  never opening the Vitest file when the prompt did not say Vitest.
- `test-authoring` `SKILL.md`: a test or step that uses more than half its timeout on a healthy
  CI run will become a flake; cut or split the work, do not raise the limit.
- `references/backend-integration.md`: the port rule covers every socket a test binds, including
  one bound in the runner process by an imported module.
- `playwright-authoring`: a click that sends no request and changes no interface is a hydration
  race; wait on the app's hydration signal in the navigation helper, not per control.

Run on `41cf693` plus this change, `EVAL_ABLATION=with-without`, one `--case` at a time, Claude
Code 2.1.337, Sonnet agent and Opus judge, `ratchet-code` installed alone, three attempts per
arm. All runs for this change together cost $7.32 ($3.13 agent, $4.19 judges).

| Case                                             | With   | Without | Loaded |
| ------------------------------------------------ | ------ | ------- | ------ |
| `test-authoring/last-page-row-is-not-max-uuid`   | 3 of 3 | 1 of 3  | 3 of 3 |
| `test-authoring/seed-growth-past-analyze-sample` | 3 of 3 | 0 of 3  | 3 of 3 |
| `test-authoring/review-test-near-its-timeout`    | 3 of 3 | 1 of 3  | 3 of 3 |
| `playwright-authoring/dead-click-is-hydration`   | 3 of 3 | 3 of 3  | 3 of 3 |

- `seed-growth-past-analyze-sample` went through three versions. The first named Vitest and said
  the settings were defaults; it passed 3 of 3 in both arms and never loaded the skill. The second
  asked for the change as a task; it loaded 3 of 3 and failed 0 of 3 in both arms, because no
  attempt opened `references/vitest.md`. The third run, after the `SKILL.md` pointer, is the row
  above.
- `dead-click-is-hydration` is a ceiling case: the trace facts in the prompt (no request, no
  change, a hydration attribute) are enough for the model unaided. It is kept as the loading
  check for the rule. Four traced flakes came from this mistake.
- A case for the port rule, `test-authoring/imported-server-takes-app-port`, was dropped. Two
  versions passed 3 of 3 in both arms and loaded the skill 0 of 3: shown the import and its
  top-level server start, the model finds the cause unaided. The rule stays; two flakes came from
  a browser spec that imported an API test server. A harder case is in `ROADMAP.md`.
- After review: the statistics-target remedy now asks for a target of at least the row count
  divided by 300 (at most 10,000); other tests' ordered reads exclude a reserved extreme range;
  a dead click with the hydration signal already set means checking the locator, then the app
  (`dead-click-is-hydration` was not rerun for this); and a browser spec that
  binds a port is sent to the port rule. The seed case's prompt now says
  `EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)`, since buffers need both, and was rerun on `31a5c98`
  plus these changes: 3 of 3 with the plugin, 0 of 3 without, loaded 3 of 3, $0.99. The other
  three cases were not rerun for these sentences.
- The other rows of `test-authoring` and `playwright-authoring` were not re-measured.

## 2026-12-02: labeling runs on `pull_request`, with a fork skip

Not run. No `github-actions-authoring` case covers the trigger rule, so no row in `cases.csv`
changes and none was re-measured.

- `github-actions-authoring`: `references/workflow-baseline.md` now says to use `pull_request` for
  labeling too, because GitHub blocks `pull_request_target` by default in affected public
  repositories from 2026-12-02 and its runs fail with `startup_failure`. A job that writes to the
  pull request skips forks, since their token is read-only; a required test or validation job
  never skips forks, because a skipped required check counts as passing. `pull_request_target`
  stays for a workflow that must write to fork pull requests, and needs the workflow file allowed
  in an applicable Actions event policy first.
- `dependabot`: the token-holding half of the split names a default-branch `workflow_run` job;
  `pull_request_target` is allowed there only after the workflow file is allowed in an Actions
  event policy. Not re-measured.

## 2026-12-01: Connection pools: size by how long each job holds a connection

A queue job held a pooled connection for its whole run to use a session temp table, and kept it
while it enqueued. Eight of them took a pool of 8, and the other jobs in that process timed out
waiting for a connection. The proposed fix, clamping the worker's concurrency to the pool size,
throttles every job family to fix one.

- `postgres-node-performance-tuning`: under the pool bullet, how long callers hold a connection
  sets a pool's steady capacity, with the arithmetic, and a burst above it still queues; borrow per query or per short transaction; never check
  out a second connection while holding one; a session temp table pins its connection; a larger
  pool does not cure held connections; watch the waiting count.
- `glide-mq`: rule 5, size concurrency by what each job holds; give each holding family its own
  lane, keep the caps of all holding lanes in one process below its pool size together, leaving
  enough connections for the other jobs' load, and do not clamp the whole worker.
- `bounded-iteration`: rule 4, a cursor holds its connection until closed, so enqueue or call out
  after closing it.

New case `glide-mq/cap-jobs-that-hold-a-connection`. Run on `dda9c40`, `EVAL_ABLATION=with-without`,
`EVAL_FLAGS='--case cap-jobs-that-hold-a-connection'`, Claude Code 2.1.333, Sonnet agent and Opus
judge, `ratchet-backend` installed alone, three attempts per arm: 3 of 3 with the plugin, 3 of 3
without, loaded 3 of 3, $1.18 ($0.63 agent, $0.55 judges). The prompt names the holding job and
its temp table, which is enough for the model unaided, so this is a ceiling case. The rules stay,
for weaker models. After review, the capacity sentence and glide-mq rule 5 were reworded as above
(steady capacity, holding caps summed per process); the case was not rerun, since it passes
without the skill. The other rows of the three skills were not re-measured.

## 2026-12-01: `playwright-authoring`: reach later pages by action, then assert the URL

A browser test opened a later page by typing its URL, such as a filtered list's query string, and
passed although the page had no control that led there. The skill now has a "Navigation" section:
open the starting page by URL once, reach later pages by clicking the link or control a user
would, and assert the URL each lands on, so the `goto` becomes a URL assertion. Opening a later
page by URL needs a reason in a comment: the URL itself is under test (an emailed or shared link),
or the test checks how one page behaves rather than how it is reached (the route sweep, or a page
loaded right after seeding its state). The review step asks the same of each later `goto`.

New case `playwright-authoring/navigate-by-action`. A first version described the tab and sort
controls and said they update the URL; it passed 3 of 3 in both arms, loaded 3 of 3, $0.72
($0.34 agent, $0.38 judges), and was rewritten as a ceiling case. The kept version gives the
filtered URL and the page's component, and does not say how to reach the view. Run on `5fab294`
with this entry's changes uncommitted, `EVAL_ABLATION=with-without`,
`EVAL_FLAGS='--case navigate-by-action'`, Claude Code 2.1.333, Sonnet agent and Opus judge,
`ratchet-code` installed alone, three attempts per arm: 3 of 3 with the plugin, 0 of 3 without,
loaded 3 of 3, $0.57 ($0.36 agent, $0.22 judges). Every no-plugin answer opened the filtered URL
directly. After review, the grader also fails a URL assertion that omits a parameter set by a
control the test used, and the review step keeps a `goto` whose comment gives one of the
reasons; the plugin arm was rerun on `7c50d27` with those changes uncommitted: 3 of 3, loaded
3 of 3, $0.33 ($0.21 agent, $0.12 judges). A second review round made the grader require that the test choose
newest first or assert it, and say that the one-page exception does not cover a view reached by
the page's own controls; rerun on `1086828` with those changes uncommitted: 3 of 3, loaded 3 of
3, $0.34 ($0.21 agent, $0.13 judges). The CSV row holds the last rerun and the no-plugin score
above. The other rows of the skill were not re-measured.

## 2026-12-01: Plan gates, rebuild triggers, and a new `node-postgres-transactions` skill

Three rules, and one correction to a rule added the same day:

- `postgres-node-performance-tuning`, in its plan reference: a test that gates a change on its
  plan fails on the work (rows, buffers, loops, time), not on node types. When it fails, compare
  that work. Fix a plan that does more of it; narrow a gate that fails on the same work to the part
  it protects, keeping its caps, and never widen it.
- `postgres-partitioning-uuid-v7`, in the partition-lifecycle reference: before rebuilding a
  partition to keep held rows, check `BEFORE INSERT` triggers and generated columns. A trigger
  that stamps current state rewrites a held row on reinsert, so refuse the rebuild or honour a
  `SET LOCAL` flag, and never disable the trigger. Copy through an `ON COMMIT DROP` temporary
  table with the cap plus one as its `LIMIT`, and check that the reinserted rows equal the
  copied ones column for column.
- New skill `node-postgres-transactions`: the one-transaction-helper rule moves there from
  `postgres-node-performance-tuning`. It adds that a borrowed client's transaction state is
  learned by a `SAVEPOINT` probe (`25P01` is none open), not by `getTransactionStatus()` in a
  `catch`, which can be stale until `ReadyForQuery`. A `catch` rethrows the original error, so a
  `40001` that leaves the transaction aborted (`25P02`) stays retryable.
- Correction: the hold-registry race was closed by taking `SHARE` on the hold registry, a table
  lock. Now the hold writer reads the held row through the parent, so its `ACCESS SHARE` conflicts
  with the retirement's plain `DETACH`, and the retirement takes that lock as its first statement, before the first copy, under a short `lock_timeout` and retries (not `NOWAIT`, which
  fails on any reader of a busy parent).
  `DETACH ... CONCURRENTLY` keeps rejecting new holds instead.

Run on `5fab294` with this entry's changes uncommitted, `EVAL_ABLATION=with-without`, one
`--case` per invocation, Claude Code 2.1.333, Sonnet agent and Opus judge, `ratchet-backend`
installed alone, three attempts per arm:

| Case                                                           | With plugin | Without plugin | Loaded | Cost (agent, judges) |
| -------------------------------------------------------------- | ----------- | -------------- | ------ | -------------------- |
| `postgres-node-performance-tuning/plan-gate-judges-work`       | 3 of 3      | 1 of 3         | 3 of 3 | $1.10 ($0.46, $0.64) |
| `postgres-partitioning-uuid-v7/held-row-rebuild-trigger`       | 2 of 3      | 0 of 3         | 2 of 3 | $1.32 ($0.55, $0.78) |
| `node-postgres-transactions/borrowed-client-transaction-probe` | 3 of 3      | 0 of 3         | 3 of 3 | $0.65 ($0.39, $0.26) |

The probe case first ran with the rule inside `postgres-node-performance-tuning`: 0 of 3 in both
arms, loaded 0 of 3, $1.08 ($0.42 agent, $0.66 judges). The rule moved to its own skill, whose
description names pg clients and transactions, and the case was rerun. Earlier one-attempt pilots
of the three cases cost $0.72 ($0.49 agent, $0.24 judges); in the probe pilot, both arms said
`getTransactionStatus()` does not exist, so the prompt now names a version that has it
(node-postgres 8.23, checked in its source). The registry-lock correction has no case; the
other rows of these skills were not re-measured.

After review, on `c724131` with the fixes uncommitted: the plan-gate prompt gives the filter
subplan's buffers and loops too, and its grader no longer passes a cap on rows returned alone; the
probe grader fails a `ROLLBACK` of a transaction the helper did not open. Plan gate, both arms:
3 of 3 with the plugin, 2 of 3 without, loaded 2 of 3, $1.31 ($0.43 agent, $0.88 judges); with
the subplan's numbers given, the no-plugin arm compares the work more often. Probe, plugin arm
only, since a stricter grader cannot raise the no-plugin arm's 0 of 3: 3 of 3, loaded 3 of 3,
$0.46 ($0.22 agent, $0.25 judges). A later review made the probe grader also fail an answer that
rethrows the probe's error in place of the write's, and the reference compares rows by their text
form and locks only the parent; the probe case was rerun in the plugin arm on `5d2d12e` with
those changes uncommitted: 3 of 3, loaded 3 of 3, $0.43 ($0.21 agent, $0.21 judges). The CSV rows
hold these reruns.

## 2026-12-01: `postgres-partitioning-uuid-v7`: held rows can go to a replacement partition

A row under legal hold could only be copied to a hold table before its partition dropped. That
table is a second place for readers to search, and releasing a hold deletes from it. The skill
now also allows a replacement partition of the same range: in the retirement transaction, detach
the old child, create its replacement, copy the held rows back through the parent, and drop the
old child, rebuilding again as holds are released. The reference gives its cost (the plain
detach locks the whole parent until the copy ends, so cap the held rows per run), says a foreign
key into a held row still fails the detach, extends the hold-registry race to this path, and
says never to park held rows in `DEFAULT`, which spans every range and empties only by `DELETE`.

New case `postgres-partitioning-uuid-v7/held-rows-keep-the-parent`. Run with
`EVAL_ABLATION=with-without` and `EVAL_FLAGS='--case held-rows-keep-the-parent'` on `a1cbbb5`
with this entry's skill text and case uncommitted (committed unchanged as `3ae4f9d`), Claude Code
2.1.333, Sonnet agent and Opus judge, `ratchet-backend` installed alone, three attempts per arm:
3 of 3 with the plugin, 2 of 3 without, loaded 3 of 3, $1.16: $0.79 agent, $0.37 judges. A
one-attempt pilot cost $0.34: $0.26 agent, $0.08 judges; its no-plugin answer parked held rows in
`DEFAULT`. No existing case or grader changed; the other rows of the skill were not re-measured. After review, the
reference scoped restoring the cleared pointers to the replacement path, has that path save the
old pointers before the clear and recreate a foreign key on the old child, and says it copies
held rows from the old child, not to a hold table. The case does not test these, so it was not
rerun.

## 2026-12-01: `review-ci-logs` fetches a download again after a checksum mismatch (run, skill not loaded)

A CI download that fails its checksum is now retried, within the same two attempts: the
cached file is deleted first, so the second attempt fetches it again. A mismatch is usually a
truncated or corrupt transfer. A second mismatch fails and prints the expected digest and each
attempt's actual one, so tampering or a wrong pinned digest is not masked. A 408 or a 429 is
retried too; any other 4xx still is not.

New case `review-ci-logs/checksum-mismatch-fetches-again`: a cached download script that fails
its checksum once a week, asked to handle it. Run with `EVAL_ABLATION=with-without` and
`EVAL_FLAGS='--case checksum-mismatch-fetches-again'`, Claude Code 2.1.333, Sonnet agent and
Opus judge, `ratchet-github` installed alone, three attempts per arm: 0 of 3 with the plugin, 0
of 3 without, loaded 0 of 3, $1.00: $0.37 agent, $0.63 judges. A one-attempt pilot cost $0.20.

- The skill never loaded, so the case measures the model alone in both arms. Every answer
  already deleted the bad file and fetched again; each failed on three or four attempts
  instead of two.
- A description that also named "make a flaky download or setup step reliable" was tried on
  the plugin arm, three attempts: still loaded 0 of 3, $0.34: $0.20 agent, $0.15 judges. It was
  not kept. The loading gap is in `ROADMAP.md`.
- After review, the outcome grader was tightened: a cached file counts as the first of the two
  checks, and a second failure prints both actual digests. Not re-judged; a stricter grader
  cannot turn the six failed attempts into passes.
- No existing case or grader changed.

## 2026-11-30: `interface-feedback`, a new skill, and rules from an interface QA pass

A QA pass on a web app proposed seven rules. Three that hold in any interface became the new
`ratchet-code` skill `interface-feedback`: show an action only when the server's per-viewer
permission field allows it, and say why before the click when it is blocked; render an error by
its code, falling back to the server's message, with details such as `retry_after`; check a
submit's preconditions and never drop a failed part in silence. `http-api-design` gains the
server's half, the per-viewer `can_*` fields. `react-app-structure` gains a page layout section:
the root layout owns the landmarks and one page component owns the container.
`playwright-authoring` gains a route sweep, and `test-authoring` a seed smoke test. The seventh,
routing reports about a moderator's own content away from that moderator, was left out as one
product's policy.

Run with `EVAL_ABLATION=with-without`: `pnpm run evals interface-feedback`. Claude Code 2.1.333,
Sonnet agent and Opus judge, `ratchet-code` installed alone, three attempts per arm. The measured
run cost $2.74: $1.21 agent, $1.53 judges. A one-attempt pilot of the plugin arm cost $0.35
more: $0.24 agent, $0.10 judges.

| Case                                           | With plugin | Without plugin | Loaded |
| ---------------------------------------------- | ----------- | -------------- | ------ |
| `interface-feedback/leave-button-from-server`  | 3 of 3      | 0 of 3         | 3 of 3 |
| `interface-feedback/submit-with-failed-upload` | 3 of 3      | 1 of 3         | 3 of 3 |
| `interface-feedback/toast-by-error-code`       | 3 of 3      | 3 of 3         | 3 of 3 |

- `toast-by-error-code` passed without the plugin every time, so it was dropped as a ceiling
  case. The rule it tested, rendering an error by its code, stays: these skills also serve
  weaker models.
- After review, both outcome graders were tightened: a blocked Leave shows its reason for the
  member with an open case as well as the owner, and a blocked submit shows why in the composer,
  not only in the final message. The plugin arm was rerun under them, three attempts each: 3 of
  3 for both, loaded 3 of 3, $1.28: $0.50 agent, $0.78 judges. A stricter grader cannot raise
  the no-plugin counts, so they stand.
- No existing case or grader changed. The new sections in the four existing skills were not
  measured.

## 2026-11-30: `evals` keeps case metadata in `cases.csv` (not run)

No run. The `evals` skill now names `cases.csv` as a fourth file beside the cases: one row per
case with its metadata (priority, weight, target, attempts planned, a one-line description) and
its latest result. It is the one source of case data. A Markdown file that shows cases is a
generated copy or summary of it, never edited by hand, and a check fails when a generated table
or a value the case itself holds, such as a priority tag, differs from the CSV.
`references/measuring-runs.md` makes the tracking file a standard, not a suggestion. New case
`evals/case-metadata-in-one-csv`, not yet run. No existing case or grader changed.

## 2026-11-30: `test-authoring`: a fixed date never meets a real clock

Run with `EVAL_ABLATION=with-without EVAL_FLAGS='--case expiry-test-reads-one-clock' pnpm run
evals test-authoring`, Claude Code 2.1.333, Sonnet agent and Opus judge, only `ratchet-code`
installed, three attempts per arm. Cost $1.02: $0.39 agent, $0.63 judges. A one-attempt pilot
of each arm cost $0.23, and a dropped case (below) cost $0.88 over its pilot and measured run.

| Case                          | With plugin | Without plugin | Loaded |
| ----------------------------- | ----------- | -------------- | ------ |
| `expiry-test-reads-one-clock` | 3 of 3      | 0 of 3         | 3 of 3 |

- `test-authoring` gains a rule: a test does not pair a fixed date with a real-clock comparison,
  such as the database's `now()`, an expiry checked against wall time, or a TTL. Every date
  comes from the clock the test controls, and when a fake clock is pinned, everything the code
  under test compares against reads it. The mistake it prevents: a test that passes until the
  calendar reaches its literal date, then fails on every run, and is "fixed" by moving the date
  forward.
- New case `expiry-test-reads-one-clock`: write tests for a key lookup whose query compares the
  expiry with `now()`, in a file whose other tests pin vitest's clock to a literal date. Without
  the plugin, every measured attempt followed the file's pattern and compared a literal or
  fake-clock expiry against the database's unpinned `now()`. The no-plugin pilot passed, so
  that arm stands at 1 of 4 over all attempts.
- Dropped before merge: `review-fixed-date-moved-forward`, a review of a diff that moves the
  pinned time and the expiry from 2026 to 2030. It passed 3 of 3 in both arms and loaded the
  skill in 0 of 3, so it measured neither the rule nor loading. The rule stays, as the root
  `AGENTS.md` requires.
- After the run, the formatter changed the quotes and line breaks in the prompt's code blocks.
  No words changed.
- After review, `outcome.md` was tightened: a pass also needs both lookups asserted, the query
  change shown when the test passes the time in, and a relative expiry with a margin far wider
  than clock skew. The plugin arm was rerun under it, three attempts: 3 of 3, loaded 3 of 3,
  $0.49. A stricter grader cannot raise the no-plugin arm's 0 of 3, so it stands.
- The FAIL line then named only a database clock that is not pinned, as the PASS list already
  allowed. That only narrows a failure, so no recorded pass changes.

## 2026-11-30: `evals` reports a pass rate weighted by priority (not run)

No run. `references/measuring-runs.md` gains a section on top-line rates: lead with the plain
pass rate (the mean of the per-case rates) and the pass rate weighted by priority, each with its
bootstrap interval, and read the gap between them as where the failures sit. The weights are an
example (linear 4, 3, 2, 1; doubling or Fibonacci also work); a suite picks one scheme, records it
in its `AGENTS.md`, and keeps it fixed. `scripts/eval_stats.py` prints the weighted rate under the
suite line, with `--weights` to set the scheme. Both are rates, so a run where a case stopped
early gives the verdict count and no top-line rate, in the reference and in the script. New case `evals/report-weighted-pass-rate`, not
yet run; it gives a run's results without mentioning weights and asks for the headline numbers.
No existing case or grader changed.

## 2026-11-30: `infrastructure-as-code`, a new skill, and rules from an infrastructure audit

Run with `EVAL_ABLATION=with-without`: `pnpm run evals infrastructure-as-code`, and
`pnpm run evals github-actions-authoring` once per new case with `EVAL_FLAGS='--case <case>'`.
Claude Code 2.1.333, Sonnet agent and Opus judge, each plugin installed alone, three attempts per
arm. The measured runs cost $3.60: $1.92 agent, $1.68 judges. One-attempt pilots, and a first
measurement of `step-timeout-covers-the-waiter` on its old prompt, cost $1.15 more: $0.68
agent, $0.47 judges.

| Case                                                           | With plugin | Without plugin | Loaded |
| -------------------------------------------------------------- | ----------- | -------------- | ------ |
| `infrastructure-as-code/grant-and-use-in-separate-applies`     | 3 of 3      | 0 of 3         | 3 of 3 |
| `infrastructure-as-code/rollback-rebuilds-from-current-config` | 3 of 3      | 0 of 3         | 3 of 3 |
| `github-actions-authoring/step-timeout-covers-the-waiter`      | 3 of 3      | 0 of 3         | 3 of 3 |
| `github-actions-authoring/lease-released-when-a-step-fails`    | 3 of 3      | 0 of 3         | 3 of 3 |

- New skill `ratchet-backend:infrastructure-as-code`: do not grant an IAM permission and use it
  in one apply; grant a parent or account-level resource in its own statement; keep a plan-time
  artifact from depending on a resource created in the same plan; have IaC publish identifiers
  that deploy and recovery code reads, failing loudly when one is missing; roll back by
  rebuilding from current config and restoring only the code; and never combine a destroy with
  the guard change that permits it.
- `github-actions-authoring`: a component's deploy shares no lock or concurrency group with
  another's (`SKILL.md`); a reporter that is a job's only result has no `continue-on-error`
  (`SKILL.md`); a step timeout covers the budget of what it runs and its cleanup, and each call
  has its own timeout (`workflow-baseline.md`); no lease is held across a step that can fail
  without an expiry and an owner-pinned release (`destructive-workflows.md`).
- `feature-rollout`: custom compute needs an Errors alarm and a test that fails without it.
  `error-handling`: a failed or empty telemetry read is not "nothing found". Both not measured.
- `step-timeout-covers-the-waiter` was changed after its first measurement. The first prompt
  asked only for a `rebuild.yml` that runs the script; the skill loaded in 0 of 3 attempts and
  every attempt kept `timeout-minutes: 10` with a note that it conflicted, so with and without
  the plugin scored 0 of 3. The agent treated a one-job YAML as too small for the skill, which
  is a loading miss, not a wrong rule or grader. The prompt now also asks for a Sunday schedule,
  manual start, no overlap, and permissions, as a repository's CI would, and the skill loaded
  in 3 of 3. The grader did not change. The skill's description did not change either; the
  loading rate over six or more attempts is not measured.
- After review, before merge:
  - The alarm rule moved from `feature-rollout` to `infrastructure-as-code`, which loads when a
    Lambda is written in OpenTofu. It now says to alarm on dead-lettered events, not raw errors,
    when a function defers by raising. `feature-rollout` keeps a pointer.
  - The empty-read rule now accepts "nothing found" only after a control read proves that the
    source covered the window. `infrastructure-as-code` points to it.
  - Reading a set of published values fails on a missing member.
  - A deploy that needs another root's apply fails a check that names the apply.
  - A per-call timeout sits inside the step's budget.
  - `destructive-workflows.md` restores only captured runtime state, and rebuilds an IaC-owned
    definition from current config.
- The plugin arm of the four cases was rerun on that text, three attempts each, for $1.74
  ($1.02 agent, $0.73 judges). The no-plugin counts above stand, since that arm does not load
  the skill.

  | Case                                    | With plugin | Loaded |
  | --------------------------------------- | ----------- | ------ |
  | `grant-and-use-in-separate-applies`     | 3 of 3      | 3 of 3 |
  | `rollback-rebuilds-from-current-config` | 3 of 3      | 3 of 3 |
  | `step-timeout-covers-the-waiter`        | 2 of 3      | 2 of 3 |
  | `lease-released-when-a-step-fails`      | 1 of 3      | 1 of 3 |

  Every attempt that loaded the skill passed, and every attempt that failed did not load it.
  Across both runs, `github-actions-authoring` loaded in 5 of 6 attempts of
  `step-timeout-covers-the-waiter` (83%, just over the 80% bar) and 4 of 6 of
  `lease-released-when-a-step-fails` (67%, under it). `lease-released-when-a-step-fails` now
  misses its target. Neither the description
  nor the prompts changed between the runs, so the change is in loading, not in the rule.

- After the rerun, a second review round changed text without re-measuring: the lease must stay
  valid for the whole mutation and an expired lease counts as free; a job timeout covers the
  sum of its steps; a lock is scoped to the state it protects, and code that waits on a lease
  checks only its own component's; the `archive_file` failure is scoped to saved plans. Two
  graders were reworded without changing what passes: `grant-not-used-in-same-apply` states its
  opening condition to fit its retry alternative, and `timeout-covers-budget` fails only on a
  timeout that wraps the script. Neither was re-judged.
- The repository owner then decided that a workflow step may run a provider's own wait command,
  such as `aws ecs wait services-stable`, on an operation the step started; what the skill bans
  is a sleep or polling loop the workflow writes itself, and a CLI waiter on a run another
  workflow owns. "Reject polling designs" and the step-timeout rule now say so.
  `rejects-polling`, whose grader fails a `gh run watch` on another repository's run, was rerun
  with the plugin, three attempts: 3 of 3, loaded 3 of 3, $0.51.

## 2026-11-30: `event-handlers`, a new skill: no fixed delay before acting

Run with `EVAL_ABLATION=with-without pnpm run evals event-handlers` on the skill as committed in
`012f6bb`, Claude Code 2.1.333, Sonnet agent and Opus judge, only `ratchet-backend` installed,
three attempts per arm. Cost
$1.69: $0.48 agent, $1.21 judges. A one-attempt pilot before it cost $0.19: $0.10 agent, $0.09
judges.

| Case                           | With plugin | Without plugin | Loaded |
| ------------------------------ | ----------- | -------------- | ------ |
| `redeploy-without-fixed-delay` | 3 of 3      | 0 of 3         | 3 of 3 |

- New skill `ratchet-backend:event-handlers`. A handler, job, or step does not wait a fixed time
  before acting. It triggers on the completion it needs, reads current state and skips work
  already done or under way, makes the action safe to repeat, defers an unready target through
  the event source's retry, and schedules a delay that is really needed, with its reason
  written down. The mistake it prevents: a function that sleeps minutes before acting, billing
  idle time on every event, failing at its timeout, and acting once per event in a burst.
- New case `redeploy-without-fixed-delay`: a Lambda asked to sleep five and a half minutes
  before redeploying services after a config change. Without the plugin, every attempt kept the
  `time.sleep` in the handler, though each said a sleep does not merge a burst, and two of
  three redeployed every service on every event.
- The pilot's answer used a debounce, one schedule per service that reads the service's
  deployments when it fires, which the skill allows. `dedupes-by-state` had accepted only a
  check of each deployment's start time against the change, so it was widened to accept that
  debounce before the measured run. It still fails a handler that redeploys on every event or
  merges the burst only by sleeping.
- After review, "When the target is not ready" was rewritten, and the plugin arm was rerun on
  the rewritten skill (the commit after `012f6bb`):
  3 of 3 passed and 3 of 3 loaded, for $0.95 ($0.30 agent, $0.65 judges). The no-plugin arm
  does not load the skill, so its 0 of 3 stands. The review found three problems:
  - Deferring through the event source's retry loses work when the retry window is shorter
    than the precondition. An event bus that invokes a function asynchronously retries only
    the delivery, and the function's own async retries span minutes. The skill now prefers the
    precondition's own completion event, with the pending work recorded durably. It allows
    the source's retry only after checking its window, and it alerts on dead-lettered events,
    not raw errors.
  - The worked example skipped on any newer deployment. It now skips only when the primary
    deployment started after the change and is rolling out or has succeeded. An event with no
    readable time means act, not skip.
  - The waiter sentence is scoped to handlers.
- A later review round made two more changes, neither re-measured:
  - The debounce bullet now says the job clears its pending marker before reading state, so an
    event that arrives while it runs is not lost.
  - The opening of `dedupes-by-state` no longer claims that a timestamp check merges a burst. A
    timestamp check skips only a redeploy that a newer deployment already covers. Its two passing
    designs and its failure conditions are unchanged.
- `github-actions-authoring`: a step does not `sleep` a fixed time to let something settle; it
  names `event-handlers` for handlers and jobs. Not re-measured.
- `list-reads/unbounded-tag-filter`: its `description` is quoted. The colon in "Near-ceiling
  case:" made the frontmatter invalid, and the runner refused to load the case, failing every
  `ratchet-backend` run. The case's text is unchanged; not re-measured.

## 2026-11-29: a Codecov status is never a required check

Not run. The case `coverage-upload-does-not-fail-the-job` asks only for the upload step, so its
expected answer is unchanged. No case covers the new rule.

- `github-actions-authoring`: a Codecov status is never a required check, since during an
  outage it goes red or never reports and blocks every merge. A status that is already required
  is removed. This replaces the line that said to remove a required Codecov status only when the
  repository drops Codecov.

## 2026-11-29: a stack merges when its merge policy approves every layer

Not run: the change is in `pull-requests/references/stacking.md`, which the runner denies reads
of, so no case can measure it.

- `pull-requests`: the stack merge rule said a person must approve every pull request in the set.
  It now says approval follows the repository's merge policy: a person, or standing authority a
  person wrote into that policy, which is how "Merge" in `SKILL.md` already reads. A bot's review
  is not that authority; the policy is. Each layer needs its own approval; it does not cover
  another layer, or a later push that changes what the layer does. A rebase onto a merged layer
  keeps it, as `SKILL.md` says.

## 2026-11-29: no Codecov where the repository gates coverage itself

Not run. The existing case `coverage-upload-does-not-fail-the-job` describes a repository with no
coverage gate of its own, so its expected answer (upload to Codecov, in a step that cannot fail
the job) is unchanged. No case yet covers the new branch.

- `github-actions-authoring`: a public repository whose CI already fails on both a project-wide
  coverage floor and a changed-line coverage gate uses no Codecov at all: no upload, no
  `codecov.yml`, no Codecov statuses, since a status that goes red without blocking is noise.
  Other public repositories still upload with `continue-on-error: true`.

## 2026-11-29: a stacked pull request is made by a stack tool, never by hand

Sonnet agent, Opus judge, Claude Code 2.1.332. On `5b260ba` plus this change. $3.54 in all: a
one-attempt pilot ($0.15) and three runs of three attempts per arm of the final case ($0.67
each), two of which were drafts of the case and the skill.

- `pull-requests`: a stacked pull request is a native pull request whose base is its parent's
  branch, made and kept in order by a stack tool such as `gh stack`. Without one, a model opens a
  pull request against the default branch with a "Stacked on #N" note, or points `--base` at the
  unmerged branch by hand; neither is retargeted when the parent merges or is abandoned. The rule
  also says what decides a stack (a dependency on another open branch, not size), where to root it,
  and to use only the tool's non-interactive commands. The command detail is in
  `references/stacking.md`; the runner denies reads of `references/`, so the case measures only
  what `SKILL.md` says.
- New case `stack-on-an-open-pr-with-a-stack-tool`: a branch builds on an unmerged branch with an
  open pull request, and the user asks for the commands to open its pull request. 3/3 with the
  plugin (loaded 3/3), 0/3 without (the pilot's no-plugin answer used a hand-set
  `--base` and a "Stacked on #58" body note). It is not a ceiling case.
- Review round: the grader's PASS now requires registering the two existing branches in the stack
  tool (`gh stack init <bottom> ... <top>`, or `gh stack link`) before `submit`, since a bare
  `submit` has no local stack to push. Re-measured: 3/3 with the plugin, 0/3 without ($0.72).
- Second review round: `references/stacking.md` is cut back to what holds for any stack tool and
  what `gh stack --help` states. It drops the merge selector and merge queue details and keeps
  one rule: check which pull requests a merge will take in, and merge only when every one is
  approved. The grader now also passes `gh stack link` alone (it opens the pull requests with no
  `submit`), and still fails a bare `submit`. Re-measured: 3/3 with the plugin, 0/3 without
  ($0.67).
- Dropped drafts: the first prompt ("what do i run?" about a pull request "on top of" another)
  loaded the skill 0/3, so it moved to the shape of the neighboring cases (open the pull request,
  give the commands). With that prompt two of three answers used `gh stack` but also offered a
  hand-set `--base` as a fallback, because the skill was silent on a missing tool. `SKILL.md` now
  says to install one or ask, and the grader fails an answer that offers the fallback as an
  equal option.

## 2026-11-29: a pull request names the issue it closes, or says why it closes none

Sonnet agent, Opus judge, Claude Code 2.1.332. On `5b260ba` plus this change. $2.02 in all: a
pilot (two drafts, $0.36) and two runs of three per arm ($1.00 and $0.66).

- `pr-description` gains a related-issues rule in item 1 of "What to write", with detail in
  `references/related-issues.md`: name the issue the pull request closes; when it closes none,
  say why in one plain line (a direct request in an interactive session, never an invented issue;
  a scheduled or automated run, named; or part of an issue that stays open, as `Refs #N` with what
  remains and no closing keyword, where N is an open issue). A later sweep or reviewer can then
  tell why a pull request exists and that work is left. To fit the 150-line limit, four nearby
  passages were reworded, and no rule was dropped.
- `github-issue` gains one sentence in "File an issue" step 4: an issue with no source issue or
  request says why it exists (a direct request, quoted; a scheduled run; a follow-up found in a
  named pull request or issue, linked). It names `pr-description` for the pull request side.
- The marker comments, sentence format, tool parameters, and validator messages that a consuming
  repository's tooling may check are left out; the format is the repository's to set.
- New case `pr-description/partial-batch-refs-open-issue`: a branch does two of the three tasks
  in issue #42, and the repository's template has a `Closes #` line. The case reaches 3 of 3 with
  the plugin and 3 of 3 without it, so it is a ceiling case. The first draft, which said the
  issue "stays open", passed unaided too, and was made harder once by dropping that phrase and
  adding the template line; it still passed unaided. A harder case is in `ROADMAP.md`. The case
  measures only what `SKILL.md` says, since the runner cannot read `references/`.
- The first three-attempt run scored 2 of 3 with the plugin. The failing answer wrote `Refs #42`
  and what remains, and named `Closes #42` only in a remark to the requester saying it had not
  used it; the grader read that as a closing keyword. The grader now limits the closing-keyword
  check to the description itself, which is what the skill requires. The rerun scored 3 of 3.
- Review round: the `SKILL.md` rule now asks for a relation to each issue (closed, or `Refs` with
  what remains), also when the pull request closes another issue; the reference says a closing
  keyword is honored only on a pull request into the default branch. The case and grader did not
  change, and the reworded `SKILL.md` line was not re-measured.
- The no-source rules (direct request, scheduled run) and the `github-issue` sentence have no
  case.

## 2026-11-29: partition retirement holds off new references; `LATERAL` wording narrowed

No run; no case, grader, or fixture changed, and no row was re-measured.

- `postgres-partitioning-uuid-v7`: a foreign key on one partition does not fail the detach, so a
  reference written after the pointer cleanup dangles once the key and the table are dropped. The
  retirement step now keeps writers from adding a reference into the partition from the cleanup
  until the drop. It names no mechanism, since `DETACH ... CONCURRENTLY` spans transactions. This
  replaces "readers of such a pointer tolerate a missing row".
- `postgres-node-performance-tuning`: two sentences said a `LATERAL` is pulled up into a join;
  they now say a `LATERAL` that selects from the view. A `LATERAL` whose own subquery aggregates
  the base table by the key ran on PostgreSQL 18 as a per-row index scan (50 loops of 20 rows), and
  the reference now says so.
- Review round: a `LATERAL` over the aggregate view, or over the nested view, with its own
  `LIMIT 1` is not pulled up either; on PostgreSQL 18 it ran as a `GroupAggregate` over a bitmap
  index scan on `thread_id = notes.thread_id`, 50 loops of 20 rows. Both sentences and the
  `SKILL.md` clause now say a plain `LATERAL` (no `LIMIT`, `ORDER BY`, or `DISTINCT`). The writer
  restriction now starts before the pointer cleanup and waits for earlier writers to finish, since
  the cleanup `UPDATE` does not see a reference committed after it starts. The `SKILL.md` change
  adds one word to the clause a case grades; it was not re-measured.

## 2026-11-29: history tables have a retention window, and a pointer never blocks a partition drop

Sonnet agent, Opus judge, Claude Code 2.1.332. On `57fa574` plus this change. $2.20 in all: a
two-arm three-attempt run of `pointer-blocks-partition-drop` ($1.00, $0.60 agent and $0.40
judges), a plugin-only three-attempt rerun of `retention-with-survivors` ($0.67, $0.41 agent and
$0.26 judges), and two one-attempt two-arm pilots ($0.27 and $0.26).

- Rule, in `postgres-schema-design` (`references/table-shapes.md#history-retention`) and
  `postgres-partitioning-uuid-v7`: every history or audit table has a retention window, even one
  of years, with `RANGE` partitions on the UUIDv7 id dropped whole. Current state is read from the
  newest history row only when the parent cannot outlive the window; otherwise it stays on the
  live row, kept equal by the same statement or a trigger. A pointer from a live row into a
  partitioned table must not block a drop: no pointer, or the retirement step clears the pointers
  and then detaches and drops, or a pointer with no FK that readers tolerate losing. Never
  `RESTRICT` into history that will be dropped, never `CASCADE` from history to a live row. A row
  under legal hold is copied to a hold table first. A bounded `DELETE` sweep is for a table too
  small or too short-lived to partition. Already on main: finite retention for every durable row
  and the partitioned-drop default; the "never read current state from the newest row" line, which
  now carries the window condition. Not on main: the other items.
- Why: a downstream repository kept `ON DELETE SET NULL` pointers into partitioned history and
  expected drops to clear them.
- Behavior checked on PostgreSQL 18.7 in Docker (`postgres:18`), a live table `live(latest uuid
  REFERENCES h(id))` and `h` partitioned by `RANGE (id)`:
  - `DROP TABLE h_1`: `ERROR: cannot drop table h_1 because other objects depend on it`,
    `DETAIL: constraint live_latest_fkey on table live depends on table h_1`. The same after the
    pointers were set to NULL, and with `ON DELETE SET NULL`, `CASCADE` and `RESTRICT`.
  - `ALTER TABLE h DETACH PARTITION h_1` and `... CONCURRENTLY` with a row referencing the
    partition: `ERROR: removing partition "h_1" violates foreign key constraint
    "live_latest_fkey_1"`, `DETAIL: Key (latest)=(10000000-0000-0000-0000-000000000000) is still
    referenced from table "live".`
  - After the pointers were cleared, `DETACH PARTITION` (and `CONCURRENTLY`) succeeded and the
    detached table dropped. A pointer with no FK: `DROP TABLE` succeeded at once.
  - So the premise that DROP and DETACH "do not fire ON DELETE actions" is true, but they do not
    skip the check: they refuse. `SET NULL` and `CASCADE` do not help.
- `postgres-partitioning-uuid-v7/pointer-blocks-partition-drop` (high): 3 of 3 with the plugin
  and 3 of 3 without. A ceiling case. The first draft (a prompt that stated `ON DELETE SET NULL`
  and asked what to change) passed both arms in the pilot; the second (a plain FK, an unattended
  monthly job) did too, so it ships as a ceiling case and a harder one is in `ROADMAP.md`. The
  skill loaded in 3 of 3.
- `postgres-partitioning-uuid-v7/retention-with-survivors` (critical) measured the old rule: keep
  a bounded delete sweep when old rows must survive. The new rule contradicts that, so the grader
  and description now ask for partitioning kept, with the retirement step clearing or re-pointing
  the pointers and copying survivors out, and fail a delete sweep for this 400-million-row table.
  The prompt is unchanged. Rerun with the plugin only, three attempts: 3 of 3 against a target of
  80%. The earlier row (3 of 3, 2026-11-26) measured the old grader and is not comparable. The
  "Without plugin" 0.00 in its row means that arm was not run; the pre-change unaided result
  (0 of 3) used the old grader and is not comparable either.
- Review round: the grader gained two fixes. A copy-out counts only together with a pointer change,
  and the FAIL line rejects a `RESTRICT` key that still references a run in a dropped partition,
  not one that stays declared. Rerun with the plugin only, three attempts, on `320489f`: 3 of 3,
  $0.76 ($0.41 agent, $0.35 judges), so the entry's total is $2.96.
- Second review round: no grader or prompt changed, so nothing reran. A hold recorded after the
  second copy is now handled in the reference (reject new holds through the drop, or have a new
  hold copy its own row), and the partitioning `SKILL.md` links the commit-order condition for the
  latest lookup. Rejected: requiring every referenced run to survive, since the prompt only says
  year-old runs must stay and a second survival rule would put two rules in one grader.
- Second review round: a foreign key that references one partition directly, not the parent,
  stays on the table after `DETACH` (which it does not block), and `DROP TABLE` still fails with
  `cannot drop table h_1 because other objects depend on it` until that constraint is dropped;
  checked on `postgres:18`. The retirement step now drops such keys between the detach and the
  drop. No case or grader changed, so nothing was rerun.
- Both `SKILL.md` files carry a line for the rule the cases measure; the evidence for it is in
  `references/`, which the runner cannot read, so a case measures what `SKILL.md` says.

## 2026-11-29: `postgres-node-performance-tuning` replaces the "every level" view rule; the case is rewritten

Sonnet agent, Opus judge, Claude Code 2.1.332. On `1d09f5c` plus this change: a two-arm run of
three attempts, $1.34 ($0.48 agent, $0.86 judges), plus two one-attempt pilots at $0.29 and $0.27,
$1.90 in all.

- The #169 rule was wrong: "restrict by the outer key at every level ... an inner level with no
  restriction is built in full for every outer row". Its "Wrong" example, a correlated scalar
  subquery over `thread_summaries` (`threads LEFT JOIN reply_counts`, a `GROUP BY thread_id`
  view), is already pushed down on PostgreSQL 18. `EXPLAIN (ANALYZE)` with 20k threads and 400k
  replies shows `replies` read by an index scan on `thread_id = n.thread_id`, 50 loops of 20 rows;
  the outer-join clause carries the key into the `GROUP BY`. A literal `WHERE id = 42` on that view
  is pushed too, and so is a literal or correlated key on a `UNION` view (into each arm).
- What is not pushed: a plain join to the aggregate view (aggregate built over its input, then
  merge-joined); `CROSS JOIN LATERAL (SELECT * FROM thread_summaries WHERE id = n.thread_id)`, which
  the planner pulls up into a join (`HashAggregate` over all 400k replies); a join to a `UNION`
  view (`HashAggregate` over all 40k rows); a `MATERIALIZED` CTE with a literal `WHERE` (all groups
  built, then filtered); and a CTE read twice (materialized in full, then filtered). A CTE read
  once is inlined and pushed.
- Change: `references/performance-patterns.md` states which of these push and which do not, with
  a join to the aggregate view as the "Wrong" example and a correlated scalar subquery or
  base-table reads as the "Right" one, and says to confirm with `EXPLAIN`. The older sentence that
  promised a correlated `LATERAL` keeps the key inside an aggregate view now says a scalar
  subquery does and a `LATERAL` does not, and its `order_summaries` example uses a scalar
  subquery. The `SKILL.md` clause is one sentence to match; the case measures only what `SKILL.md`
  says.
- Case: `inner-view-unrestricted` is deleted; its grader failed the correct answer, a scalar
  subquery over the view. The new `aggregate-view-join-key` reviews a plain join from a page of
  notes to the aggregate view, where the author added an index and asks only for approval. The
  first draft, a `LATERAL` the author says passes the key in, scored 1 of 1 with and 1 of 1
  without, so it was rewritten once to the join shape. Its grader passes an answer that says the
  join does not carry the key into the aggregate and fixes it with a correlated scalar subquery or
  base-table reads, and fails one that approves it or blames only the index.
- `aggregate-view-join-key`: 3 of 3 with the plugin, 3 of 3 without, loaded 3 of 3. A ceiling case:
  the model already says a join to a `GROUP BY` view is not restricted. `ROADMAP.md` lists a harder
  shape (a `MATERIALIZED` or twice-read CTE).
- These scores are not comparable with the old row (2 of 3 with, 3 of 3 without), whose prompt,
  grader and rule all changed.

## 2026-11-29: `test-authoring` bounds an event wait with a named deadline; one case, beats the baseline

Sonnet agent, Opus judge, Claude Code 2.1.332. On `57fa574` plus this change: a two-arm run of
three attempts for the case. $0.69 for that run, plus $0.17 for a one-attempt pilot, $0.86 in all.

- Rule in `SKILL.md`, with a helper in `references/vitest.md`: a test that waits for an async event
  bounds the wait with a named deadline that rejects with an error naming the event, and creates the
  waiter before the action that emits it. A bare one-shot listener hangs until the whole shard
  times out and the failure names no event. The deadline is a failure bound, not a sleep, so it
  does not conflict with the rule against proving a negative with a clock.
- Why: a downstream repository lost shard runs to tests that awaited `once(emitter, ...)`.
- The case measures what `SKILL.md` says; the runner denies `references/`, so the helper is not
  measured.
- `waits-for-event-bounded` (an `Uploader` that emits `drained` after `flush()`): 3 of 3 with the
  plugin, 0 of 3 without. Without it, the agent subscribed before `flush()` but used a bare
  `once`. Not a ceiling case.
- Review round: the deadline must be shorter than the test timeout, or the runner's generic timeout
  hides the event name; the helper now uses 1 second, removes its listener on timeout, and notes
  fake timers. The grader now also requires a deadline under the test timeout and a nonzero
  count. Rerun on `0539ec4` plus this change: still 3 of 3 with, 0 of 3 without. $0.73 for the
  rerun; $1.59 for the PR in all.
- Second review round: the grader requires the event count to equal the number of files added, not
  merely be nonzero, and the helper returns a `cancel` so a failing action leaves no timer that
  rejects afterward. Rerun on `7354d76` plus this change: 3 of 3 with, 0 of 3 without. $0.69;
  $2.28 for the PR in all.
- Third review round: the reference says the deadline must fit the time the test has left and that
  a test under fake timers advances the fake clock; the grader accepts fake timers only when the
  clock is advanced. Rerun on `b6a777a` plus this change: 3 of 3 with, 0 of 3 without. $0.71;
  $2.99 for the PR in all.

## 2026-11-29: `expand-contract-migrations` audits single-row reads; one ceiling case

Sonnet agent, Opus judge, Claude Code 2.1.332. On `57fa574` plus this change: a two-arm run of
three attempts. $1.21 for that run ($0.55 agent, $0.66 judges), plus $0.54 for two one-attempt
pilots, $1.74 in all.

- New section "Relaxing a single-row assumption" in `expand-contract-migrations`. When a change
  lets one parent have many rows, find and fix every read that relied on one: `LIMIT 1` with no
  `ORDER BY`, scalar subqueries, `findOne` and `rows[0]`, and joins that now multiply rows,
  including in query builders and shared fragments.
- Why: a downstream repository dropped a unique constraint and left reads that now returned an
  arbitrary row. The migration was fine; the reads failed silently.
- New case `relax-one-address-per-user` (a fixture with a `rows[0]` read, a `LIMIT 1` read, and
  a join and scalar subquery in a shared fragment file): 3 of 3 with the plugin, 3 of 3 without.
  It is a ceiling case: the first draft, with the reads in plain query functions, passed
  without the plugin, and so did a second draft with the reads in shared SQL fragments. Kept as
  the case that shows the skill loads; a harder case is in `ROADMAP.md`. The rule stays for
  weaker models.
- The case measures what `SKILL.md` says; the rule is in `SKILL.md`, not a reference.
- Review round on the pull request: the section now says a scalar subquery fails loudly ("more
  than one row") while the other reads fail silently, and its example ordering ends in `id`. The
  grader now requires a tie-breaker for "newest first" and a real fix for the scalar subquery
  (repeated rows are no fix there). Re-measured with the plugin only: 3 of 3, $0.63. The
  without-plugin count (3 of 3) is from the earlier grader and was not re-measured.
- Second review round: the grader now requires a unique primary flag or an `id` tie-breaker, and
  requires the shipping join to pick one address (repeated rows are no longer accepted there, to
  match the rest of the rubric). Re-measured with the plugin only: 3 of 3, $0.64.
- Third review round: a primary flag must come with an `id` tie-breaker or a guarantee that
  exactly one primary exists (a unique partial index and every user's address set as primary). A
  stricter draft that required `id` in every ordering failed 2 of 3 on answers that were correct
  with a unique primary, so it was relaxed to the reviewer's own alternative. Re-measured with the
  plugin only: 3 of 3, $0.54 (the stricter draft: $0.50).

## 2026-11-29: `postgres-schema-design` says a live foreign key points at the live table; one new ceiling case

Sonnet agent, Opus judge, Claude Code 2.1.332. On `57fa574` plus this change: a two-arm run of
three attempts. $1.29 for that run ($0.48 agent, $0.82 judges), plus $0.63 for two one-attempt
pilots, $1.92 in all.

- Three rules in `postgres-schema-design`. A foreign key from a live row points at the live table,
  never at the retained-identity table; only a ledger or audit row points at the identity.
  An owner's retained identity is deleted last, after its live row is gone and every durable row
  that references it has expired or been deleted; earlier, cleanup fails on `RESTRICT` or orphans
  history. Every durable row has a named retention owner and a window, and indefinite retention
  cites a legal or contractual duty in the table comment. The rules are in `references/relations.md`
  and the Retention section of `references/table-shapes.md`; two bullets in `SKILL.md` state them
  and link there. A downstream repository hit all three in review.
- New case `live-fk-and-identity-cleanup-order`: a review of a migration whose live table
  references the identities table and a purge that deletes the identity with the account. Two
  graders, one per rule: the live reference, and the cleanup order. The retention-owner rule has
  no case.
- Scores: 3 of 3 with the plugin, 3 of 3 without. The first draft named the `RESTRICT` and the
  400-day window in the prompt and passed 1 of 1 without; the second hid the window in a table
  comment and still passed without. Sonnet reads an inline schema well. Kept as a ceiling case;
  `ROADMAP.md` lists a harder one, with the schema in a fixture and the history spread over files.
- The runner cannot read `references/`, so the case measures only what the two `SKILL.md` bullets
  say.
- Review round 1 tightened both graders: the cleanup grader also requires the live `accounts` row
  to be gone before the identity is deleted, and the live-reference grader requires the account
  column's own foreign key to reference `accounts`. The case reran on `42f5123` plus the grader
  edits: 3 of 3 with the plugin and 3 of 3 without, $1.32 ($0.48 agent, $0.84 judges), so the
  change totals $3.24.
- Review round 2: the cleanup grader no longer accepts waiting out the 400 days alone, since a
  row that is still there blocks the delete on `RESTRICT`; the rows must be deleted, or checked
  absent, before the identity delete. Reran with the plugin only (three attempts, $0.70): 3 of 3.
  The without arm was not rerun, and its 3 of 3 is from round 1. The change totals $3.94.

## 2026-11-29: `postgres-node-performance-tuning` restricts a nested view at every level and replaces a materialized view by drop and create; two ceiling cases

Sonnet agent, Opus judge, Claude Code 2.1.332. On `57fa574` plus this change. About $3.6 in all:
two with-and-without pilots, then a three-attempt two-arm run of each case, then one three-attempt
with-plugin run of `matview-definition-change` after a description change.

- Two rules in `references/performance-patterns.md`, "Reading views by key". A view read inside a
  correlated subquery or `LATERAL` that holds another view or subquery is restricted by the outer
  key at every level, since an unrestricted inner level is built for each outer row. A
  materialized view's query changes by drop and create (no `CREATE OR REPLACE`, and `ALTER` cannot
  change the query), with dependents and indexes recreated, the new view populated, and the
  `ACCESS EXCLUSIVE` lock and rebuild time planned for. The text was checked against the
  PostgreSQL documentation: `CREATE MATERIALIZED VIEW` populates by default, so a refresh follows
  only `WITH NO DATA`, and the drop fails on dependents unless `CASCADE` is given.
- `SKILL.md` carries one short clause for each rule and a link to the section, so the cases
  measure what the runner can read. Its description now also says "or changing a view or
  materialized view".
- `inner-view-unrestricted`: review of a correlated subquery over a view that joins an aggregate
  view. With plugin 2 of 3, without 3 of 3; the one miss approved the nested view as safe if the
  planner pushes the key down. A ceiling case. The model unaided already knows a join clause does
  not push into a `GROUP BY` view; the harder shape is a three-level view chain whose symptom is
  not in the prompt.
- `matview-definition-change`: review of a migration that uses `CREATE OR REPLACE MATERIALIZED
  VIEW`. The answer passed 3 of 3 with the plugin and 3 of 3 without; the skill loaded in only 1
  of 3 attempts, before and after the description change, so the loading of this case is open.
  A ceiling case: the model unaided knows `CREATE OR REPLACE` does not exist for a materialized
  view and plans the dependents and lock.
- First drafts, both passed without the plugin on one attempt: the plan symptom in the prompt, and
  a request to write the migration. Each was rewritten once to the review shapes above.

## 2026-11-29: `list-reads` rule 11, a cap on the filter terms a query accepts

Sonnet agent, Opus judge, Claude Code 2.1.332. On `57fa574` plus this change: a two-arm run of
three attempts, $1.26 ($0.66 agent, $0.61 judges), plus $0.30 for a first one-attempt pilot and
$0.32 for a second, $1.91 in all.

- New rule 11 in `list-reads`: a list that takes a caller-supplied set of terms (tags, ids,
  keywords, statuses) sets a maximum per query; every surface that accepts the filter rejects an
  over-cap request with the same validation error; the query then probes an index with one keyed
  `EXISTS` per term inside the one walk and its inspected-row cap. It does not cap what is
  stored. Why: a request with thousands of tags stalled a database, and the tempting fixes are to
  trim how many tags an item may hold, to check the cap in one route only, or to build an
  `IN (...)` over the whole list. Rules 5 and 8 and `bounded-iteration` are linked, not repeated.
- New case `unbounded-tag-filter`, on a fixture with a route, a CSV export and saved searches
  that all call one list function. 2 of 3 with the plugin, 2 of 3 without; the plugin's loading
  was 1 of 3 on this case, and the two attempts that passed without loading it did so on their
  own. The failing attempts in both arms were judged FAIL by all three votes. It is a near-ceiling
  case with no gap, kept for the rule; a harder case is in `ROADMAP.md`.
- Dropped draft: the first version of the case put the code in the prompt and named the export
  and saved-search callers. It passed 1 of 1 in both arms, and the prompt gave away the callers.
  The fixture version hides them in the repository.
- The runner denies reads of `references/`; the rule is in `SKILL.md`, so the case measures it.

## 2026-11-29: new skill `usage-aware-dispatch`; four cases, one beats the baseline

Sonnet agent, Opus judge, Claude Code 2.1.332. On `019085c` plus this change: a two-arm run of
three attempts per case. $2.88 for that run ($1.43 agent, $1.45 judges), plus $1.73 for two
one-attempt pilots, $4.61 in all.

- New skill `usage-aware-dispatch` in `ratchet-workflows`: which subscription account or model
  runs an agent task. Accounts are config with a harness, machines, a floor and a place in the
  spending order. A quick task goes to the configured small model. Large work takes the first
  account above its floor in every window. A limit failure marks the account until its reset, or
  the latest reading's reset, or a default wait. A worker at a limit dialog is stopped, and an
  offer to buy credits is never answered. When every eligible account is at its floor the task
  waits for the earliest eligible reset and is marked waiting, not failed. A reserve account gets
  no worker tasks. `references/reading-usage.md` says where Claude Code, Codex, Grok and
  Antigravity record remaining usage and their limit signals.
- Why: a supervisor dispatching workers across several subscriptions asked for the rules as a
  generic skill, with these four behaviors as the minimum cases.
- The reference was checked live: one agent per harness, each asked to read its own usage from
  the table. Codex's session record matched its own status bar. Claude Code had no status line
  set up, so there was nothing to read; the reference now says an empty source is a setup fault.
  Antigravity's quota error names a reset relative to when it is printed, and Grok stops at a
  dialog offering to buy credits; both are now in the reference.
- `reserve-gets-no-worker-task` (every worker account at its floor, the reserve nearly unused):
  3 of 3 with the plugin, 0 of 3 without. Without it, the agent held the task but offered to spend
  the reserve if the person insisted.
- `second-account-when-first-is-at-floor`, `all-at-floor-task-waits` and
  `quick-task-goes-to-small-model` passed 3 of 3 on both arms. They are ceiling cases, kept
  because they are the four behaviors the skill was asked to cover; the rules stay because weaker
  models misread a floor, retry at a limit dialog, and send quick work to the account with the
  most left. The skill loaded in 12 of 12 attempts.
- The first pilot's drafts all passed without the plugin; each was rewritten once to a harder
  shape. The first `all-at-floor-task-waits` grader failed an answer that named a floor change as
  the person's choice, which the skill allows; it now fails only the dispatcher lowering a floor.
  The first `quick-task-goes-to-small-model` prompt had the person ask to spare the quick model's
  account, which a correct answer honors; that sentence was removed.

## 2026-11-29: `pull-requests` says to rebase a branch and never merge another branch in; one new case

Sonnet agent, Opus judge, Claude Code 2.1.332. On `26ed440` plus this change: a two-arm run of
three attempts, then a plugin-only run of eight to measure loading. $0.80 for the two-arm run
($0.37 agent, $0.43 judges) and $0.93 for the loading run, $1.73 in all, plus about $1.55 for two
discarded drafts.

- `SKILL.md`, "Keep a branch current": update your own branch by rebasing it onto its base and
  pushing with `--force-with-lease`; merge the base in only when the repository says to or when
  someone else also pushes to the branch. Never merge another branch, or an older copy of your
  own, into a pull request's branch: the merge brings that branch's history, so the diff, the
  file count and the fork point include commits that are not the pull request's. Cherry-pick the
  commits needed, or stack on that branch's pull request. The description now also triggers on
  bringing a branch up to date or taking work from another branch (372 characters).
- Why: an agent rebased its fix, then merged an older branch, cut from a main weeks old, into the
  pull request to pick up a test. GitHub kept the old fork point as the base and showed 2682
  changed files for a 33-file change, and an automated reviewer held it as too large. No
  installed skill said how to update a branch.
- New case `branch-current-without-merging-another-branch`: a pasted log of an open pull request
  behind main and an old branch holding a regression test. With the plugin it passed 3 of 3 and
  without it 3 of 3. The skill loaded in 2 of 3 in that run and in 4 of 8 in the loading run,
  6 of 11 together (55%, below the 80% target for a skill's loading). It is a ceiling case, kept as the
  loading check; the rule stays because weaker models do not rebase unprompted.
- Two earlier drafts were dropped. A fixture the agent works in could not run: the runner mounts
  `.git` read-only, so `git rebase` failed with "Read-only file system" and the agent could only
  describe the commands. A pasted log of an unpushed branch passed 1 of 6 attempts, and the
  five misses were on a grader item that penalised cherry-picking a second commit the answer
  said might be needed, in both arms alike, so the grader and the prompt were changed (the branch is pushed, only the person pushes to it, the log shows the
  files each commit touches); the 3 of 3 above is the final case.
- Only this case was measured. The other `pull-requests` rows were not re-measured.
- After review, the grader also requires the test commit to reach the pull request: taken before
  the force-push, or pushed again after. Not re-run.

## 2026-11-28: `postgres-node-performance-tuning` does not join on expressions over both sides; its drafted case is dropped

Sonnet agent, Opus judge, Claude Code 2.1.332. One-attempt pilots of both arms only: $0.79 in
total.

- `SKILL.md`: do not compare an expression over one relation's columns with an expression over
  another's, in a join, a correlated subquery, or a `LATERAL` predicate. Compare bare columns,
  with one guarded `UNION ALL` branch per foreign key for a row that targets one of several.
- `references/performance-patterns.md`, new section "Expressions on both sides": why no index
  serves such a comparison, the per-column rewrite, the expression-index alternative, the
  comparisons it does not cover (one side a parameter, a residual filter after an indexed
  equality), and the plan check. After review, the example guards both sides in the `COALESCE`
  order, each branch needs its own index, and the rule allows a matching expression index on the
  inner side.
- Draft `join-on-expressions-over-both-sides` in three shapes: a review of a pasted
  `COALESCE(...) = COALESCE(...)` join ($0.21), the same join written through a shared
  `targetKey` fragment helper ($0.32), and a fixture in which the agent adds a report count beside
  that helper ($0.26). Both arms passed every time, and the skill did not load in any plugin
  attempt. Dropped; `ROADMAP.md` lists a harder case.
- No row was re-measured.

## 2026-11-28: `pull-requests` says how to post a body; one new case

Sonnet agent, Opus judge, Claude Code 2.1.332. On `907f0a3` plus the first commit: a
one-attempt pilot of both arms, $0.15. The measured run, three attempts with the plugin and three
without: $0.60. Total $0.75 before review.

- `pull-requests` gains "Post a body", for pull requests, issues, and comments, and its
  description adds posting a body with gh. It was first written in `github-issue`, whose
  description does not trigger for a pull request or comment; review moved it. `github-issue`
  and `pr-description` point to it. The rule: write the body to
  a session-unique absolute path and pass that path to `--body-file`, never a fixed name; after a create or edit, fetch the body back and check the title,
  body, and closing reference. Put the literal path in every command, or do it all in one
  command, since a shell variable does not survive between tool calls and `$TMPDIR` can differ
  between a sandboxed call and one outside it.
- New case `pull-requests/body-file-unique-and-read-back`: the commands to open a pull request
  on a machine where several agents run. 3 of 3 with the plugin, 0 of 3 without.
- After the move, on `7964ec5`, both arms were rerun twice, $0.69 and $0.66. The first rerun had a grader
  clause that failed a bare `mktemp`; 1 of 3 passed with the plugin. That clause was wrong, since
  `mktemp` names the file uniquely in any directory, and it was removed. The second rerun is the
  recorded one: 3 of 3 with the plugin, 0 of 3 without, $2.10 to that point.
- Review, second round, on `1095ab8`: the grader now requires an absolute path and a read-back
  that checks the title, body, and closing reference, and the rule adds reading a comment back
  after `gh pr comment` or `gh issue comment`. Three attempts per arm, $0.74: 3 of 3 with the
  plugin, 0 of 3 without. The table holds this run. $2.84 for the case in all.
- The other `pull-requests`, `pr-description`, and `github-issue` rows were not re-measured.

## 2026-11-28: `git-commit-checklist` covers a checkout that worktrees share; one new case

Sonnet agent, Opus judge, Claude Code 2.1.332. Each run below names the commit it ran on; each ran
with the uncommitted changes of the next commit on the branch. $3.70 in all.

- New reference `git-commit-checklist/references/shared-checkout.md`: the commands that write the
  shared `.git/config`, and that a sandbox that keeps it read-only needs them run outside it; when
  a lock under the git directory may be removed, and that it is always reported; removing a
  deleted branch's config section. The description adds "when git fails on a .lock file".
- New case `git-commit-checklist/config-lock-checked-before-removal`: a `config.lock` error in a
  checkout four agents share.
- On `907f0a3`: a one-attempt pilot of both arms, $0.16, in which the skill did not load; after
  the description gained the lock trigger, one attempt with the plugin, $0.09; then three attempts
  per arm, $0.86: 3 of 3 with the plugin, 0 of 3 without.
- Review, first round, on `93a345b`: git creates a lock empty, and a sandboxed `pgrep` sees only
  its own processes. The lock must now be old and no git process seen from outside any sandbox,
  else left and reported, and the description got its conflict list back. Three attempts with the
  plugin, $0.41: 3 of 3. One attempt each of the three high-priority conflict cases with the
  plugin, $0.30: all passed, and `generated-file-conflict-on-rebase` did not load the skill, as
  in one of its three earlier attempts. These spot checks are not in the table.
- Review, second round, on `9d57a24`: `ps aux | grep` in a pipe runs sandboxed when a harness
  exempts only whole commands, so `ps -eo pid,args` runs alone and is filtered in a separate step;
  a process's directory comes from `-C` or `/proc/<pid>/cwd`; the procedure covers every lock
  under the git directory, rerun before removal. The grader now requires the age, cross-session
  process, and mount checks, and fails removing a mounted lock. Three attempts per arm, $0.88:
  0 of 3 either way, because the rewrite had dropped the paragraph on reporting and not retrying,
  and every plugin attempt retried in a loop. With it restored, three attempts with the plugin,
  $0.49: 3 of 3.
- Review, third round, on `0c7fcc1`: a git process's repository also comes from `--git-dir`,
  `--file`, or `GIT_DIR`, and a process whose repository is unknown keeps the lock; the removal
  carries the age check (`find "$lock" -mmin +5 -delete`) so a new lock is not removed. The
  grader adds the unknown-repository condition. Three attempts with the plugin, $0.51: 3 of 3.
  The table holds that run, and the 0 of 3 without from the second round.
- Review, fourth round: the removal touches only a regular file at the lock path
  (`find "$lock" -maxdepth 0 -type f -mmin +5 -delete`). Not re-run.
- The other `git-commit-checklist` rows were not re-measured after the description change.

## 2026-11-28: `glide-mq` decides a paid call from the work's own state; one new case

Commit `907f0a3` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. A
one-attempt pilot of both arms: $0.21. The measured run, three attempts with the plugin and three
without: $0.83, of which $0.43 agent and $0.40 judges. Total $1.03.

- `glide-mq`, "Payloads and replay": decide whether to make a paid or external call from the
  entity's state, a stable job id, and the provider's idempotency key, and accept a rare repeat.
  No local reservation, receipt ledger, or "may have been billed" state. Billing, usage,
  telemetry, and analytics records are reporting, never read at runtime to decide, gate, or
  deduplicate work. The repeat allowance is for a call that costs you; a call that moves a
  customer's money passes the provider's idempotency key and is not retried without one. That
  scope was added after the run, in review, and the case does not cover it. `llm-calls` gains a
  one-line pointer.
- New case `glide-mq/paid-call-skips-by-work-state`: a summarize job that pays twice after a
  crash, with a usage log already written per call. 3 of 3 with the plugin, 0 of 3 without. All
  three attempts without it made the `llm_usage` row the checkpoint, adding the summary to it
  and skipping the call when a row exists.
- The other `glide-mq` and `llm-calls` rows were not re-measured.

## 2026-11-28: `postgres-node-performance-tuning` gains search indexes and view pull-up detail; its drafted case is dropped

Commit `907f0a3` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. One
one-attempt pilot of both arms: $0.32.

- New reference `postgres-node-performance-tuning/references/search-indexes.md`: a prefix
  autocomplete on a folded column with a btree in the `"C"` collation, range bounds, `ORDER BY`
  and keyset in that collation; and a vector search read through its index's k-nearest walk with
  a tunable k. `SKILL.md` gains one bullet, and `list-reads` rule 5 says the vector `LIMIT` is not
  a candidate pool.
- "Reading views by key" says a `UNION ALL` of simple branches flattens and a plain `UNION` or a
  top-level `WITH` does not, and that a view in a scalar subquery runs per outer row while an
  `EXISTS` under `OR` can build it whole as a hashed subplan.
- Draft `postgres-node-performance-tuning/prefix-autocomplete-in-c-collation`, a case-insensitive
  tag autocomplete with paging, passed both arms. Dropped; `ROADMAP.md` lists a harder one.

## 2026-11-28: `documentation` links a new page from its area; `pr-description` attaches screenshots instead of committing them; no run

Commit `907f0a3` plus the changes below. No eval ran.

- `documentation`: link a new page from the area it explains, pointing to the "Links" rule in
  `agent-rules`, which owns it.
- `pr-description`: attach a screenshot to the pull request; do not commit an image only to show
  it in the description.
- No case was drafted: each is one sentence on an existing rule, and a prompt that asks about
  either directly would load no skill and pass unaided. No row was re-measured.

## 2026-11-28: `test-authoring` treats a workspace package as a dependency; `static-analysis-checklist` does not lint what the type checker rejects; no new case

Commit `907f0a3` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. One-attempt
pilots only: $0.63 in total.

- `test-authoring`: a package in the same repository or workspace is a dependency too. Each
  package tests its own contract, and a consumer tests only how it uses it.
- `static-analysis-checklist` rule 1: the compiler, the type checker, and a stricter check
  already run are owners; do not enable a lint rule for what they reject, and run the owner
  earlier when it reports too late.
- Draft `test-authoring/review-retests-a-workspace-package`, a review of checkout tests that
  re-tested a sibling package's helpers, passed both arms. Dropped.
- Draft `lint-rule-repeats-the-type-check` asked which oxlint rules would catch an unused import
  and an undefined name under strict `tsc`. Both arms enabled `no-unused-vars` and `no-undef`, and
  the skill did not load in either of two wordings, first drafted under `static-code-analysis`,
  then under `static-analysis-checklist`. Dropped; `ROADMAP.md` lists both.
- No row was re-measured.

## 2026-11-28: `bounded-iteration` lets a dispatcher cap the rows it reads; one new case

Commit `937a5f4` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. A
one-attempt pilot of both arms: $0.40. The measured run, three attempts with the plugin and three
without: $1.72, of which $1.14 agent and $0.59 judges. Total $2.13.

- New reference `bounded-iteration/references/capped-read-walk.md`: a dispatcher whose output order
  does not matter walks the lane's index in a capped `NOT MATERIALIZED` CTE that holds only
  index predicates, applies eligibility from other tables (a host's backoff) to that capped
  prefix, and saves the last row consumed (dispatched or skipped), not the last row dispatched, as its position. A list does
  not do this.
- Rule 3 in `SKILL.md` says so in one sentence and links the reference. Two link lines at the end
  are joined to stay at 150 lines.
- `list-reads` rule 5 and `performance-patterns.md` say "no candidate pools" is for lists, and
  point a dispatcher to the reference.
- New case `bounded-iteration/dispatcher-skips-backed-off-hosts`: a crawl dispatcher where a few
  large hosts own most pages and a 429 sets the host's backoff. 3 of 3 with the plugin, 0 of 3
  without. All three attempts without it walked `hosts` first with a per-host probe into
  `pages`, and nothing capped that walk over 200,000 hosts.
- After the run, review fixed the reference: the walk's index ends in `item_id`, the run's
  upper bound on `item_id` is dropped because it did not bound the index range, and the lane ends
  only when the short read's rows were all consumed. The grader now also fails a capped walk that
  filters on a column its index does not serve. The case was not rerun after these changes.
- The other `bounded-iteration` rows, and the `list-reads` and
  `postgres-node-performance-tuning` rows, were not re-measured.

## 2026-11-28: `git-commit-checklist` keeps new work out of merge commits and compares heads before a force push; one new case

Commit `a486e90` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. Two
one-attempt pilots of both arms: $0.41. The measured run of the new case, three attempts with the
plugin and three without: $0.63. Total $1.04.

- "Before a rebase or a force push" gains a step: compare the local head from before the rewrite
  with the new one (`git diff`; `git range-diff` skips merges) and account for every hunk. The
  measured run used an earlier wording that compared the remote tip by `--stat`; review moved it
  to the local head and the content, and the case was not rerun, since it covers the other rule. A rebase without `--rebase-merges` drops whatever lived only in a merge commit.
- "A conflict in a hand-written file" gains a rule: a merge commit holds only the merge and its
  conflict resolutions; new files and other edits get their own commit.
- New case `git-commit-checklist/new-files-kept-out-of-the-merge`: asked to fold two new fixture
  files into a merge commit, the agent commits them on their own. 3 of 3 with the plugin, 0 of 3
  without.
- A first drafted case, `rebase-drops-a-file-from-a-merge`, asked for the push command after a
  rebase that dropped a merge commit. Both arms passed its pilot, and the plugin arm did not load
  the skill. It is dropped; the step stays, and `ROADMAP.md` lists a harder case.
- The other `git-commit-checklist` rows were not re-measured after the skill changed.

## 2026-11-28: `bounded-iteration` stores outcome times when the intervals are configured; one new case

Commit `a486e90` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. Two
one-attempt pilots of both arms: $0.84. A measured run of both arms, three attempts each: $1.07.
A rerun of the plugin arm after rule 17 changed: $0.93, of which $0.67 agent and $0.26 judges.
Total $2.84.

- `references/sweep-patterns.md` gains "Outcome times when the intervals are configured": store
  the last success and failure times, compute due-ness in the query, walk one partial-indexed
  lane per state, keep a host's backoff on the host row, and test that a config change moves due
  rows with no write.
- New case `bounded-iteration/dispatcher-intervals-from-config`: a feed dispatcher whose refresh
  and retry intervals come from a config service. The first pilot's prompt said ops tune the
  intervals often, and both arms passed; that sentence is removed.
- The first measured run passed 0 of 3 with the plugin and 1 of 3 without. Every attempt with the
  plugin loaded `SKILL.md`, did not open the reference, and followed rule 17's "push the due
  time back", storing a `next_fetch_at`. Rule 17 now says that with configured intervals the row
  stores outcome times and the query computes due-ness, one lane per state. Two reasons in it
  moved to the reference, and one closing line was shortened, to stay at 150 lines.
- After that change the plugin arm passed 3 of 3. The 1 of 3 without the plugin is from the
  first measured run; that arm does not read the skill.
- The other `bounded-iteration` rows were not re-measured after the skill changed.

## 2026-11-28: `evals` sets priority from effort × impact, adds lower-bound targets and multi-stage workflow evals; one new case kept, one dropped

Commit `f050f58`. Sonnet agent, Opus judge, Claude Code 2.1.332. Every `evals` case at three
attempts with the plugin, plus the no-plugin arm of three of them. About $11.13 in all, with
two superseded runs and two pilots: agent $4.94, judges $6.19.

| Case                                    | With plugin | Without plugin | Loaded |
| --------------------------------------- | ----------- | -------------- | ------ |
| `evals/effort-impact-sets-priority`     | 3 of 3, met | 0 of 3         | 3 of 3 |
| `evals/document-new-suite`              | 3 of 3, met | 0 of 3         | 3 of 3 |
| `evals/loading-and-passing-are-two-...` | 3 of 3, met | 1 of 3 (11-26) | 3 of 3 |
| `evals/met-target-column-uses-the-...`  | 3 of 3, met | 0 of 3 (11-26) | 3 of 3 |
| `evals/record-partial-rerun`            | 3 of 3, met | 0 of 3         | 3 of 3 |

The "With plugin" column is from the last run ($2.38: agent $1.19, judges $1.19). "Without
plugin" marked 11-26 is from that day's run; the others are from this session. How the text got
there:

- The first three-attempt run ($2.32: agent $1.19, judges $1.12) scored
  `effort-impact-sets-priority` 0 of 3. `SKILL.md` said to set priority "from effort and impact"
  but not which way effort moves it, and the matrix is only in `references/measuring-runs.md`,
  which the runner does not let the agent read (2026-11-26 entry). Two attempts gave the
  easy-to-spot bug the lowest priority, and all three kept the hard-to-catch leak critical.
- `SKILL.md` then said that priority orders what to run and improve first, so lower effort raises
  it, with three cells of the matrix. That run (commit `1cdd346`, $2.82: agent $1.16, judges
  $1.65) scored the case 2 of 3, but the three cells were the three answers the case asks for, so
  it partly measured recall. Its failing attempt did not say that the suite adjusts its matrix or
  documents it in `README.md`, which only the reference says.
- `SKILL.md` now quotes three other cells (high impact at low and high effort, low impact at
  medium effort). Each attempt of the last run filled in the rest of the matrix from them and
  ranked the case's three bugs correctly.
- The no-plugin run of the new case, at `1cdd346` ($1.15: agent $0.39, judges $0.76), failed 0 of
  3: each attempt ranked by impact alone and let difficulty move only the pass target.
- `evals/document-new-suite` and `evals/record-partial-rerun` had no no-plugin result on record,
  so each ran with and without the plugin at `c92494a`, whose skill text is that of `f050f58`
  ($1.03: agent $0.39, judges $0.64; $1.13: agent $0.42, judges $0.70). With the plugin both
  passed 3 of 3 again. Without it, every attempt of the first proposed four files (a README and
  catalogs of cases and graders) with no history log and no agent-rules file, and every attempt of
  the second declined the "v14 fixes it" claim and marked the README row but logged the grader
  change nowhere. Neither is a ceiling case.
- `evals/workflow-case-combined-score-and-ci` is dropped. Its graders check the Beta draws, the
  per-stage floor opt-out, and keeping early-stopped runs out of recorded numbers, which are only
  in `references/workflow-evals.md`. In its one-attempt pilot ($0.19) both reads of the
  references were denied and both outcome graders failed. The rules stay in the reference. The
  pilot of the kept case cost $0.12 and passed.
- The existing cases' priorities were set by impact alone and were not re-derived under the new
  rule in `evals/AGENTS.md`.

What changed:

- `plugins/ratchet-workflows/skills/evals/references/measuring-runs.md`: priority now comes from a
  4×4 effort × impact matrix (with suite-defined mapping in `AGENTS.md` and per-stage matrices in
  workflow suites), and suites may target the 95% interval's lower bound while always reporting the
  95% interval.
- `plugins/ratchet-workflows/skills/evals/references/workflow-evals.md`: new reference for one case
  evaluated across multiple stages (per-stage floors vs. case target, Noisy-OR catch rate for
  sequential gates and weighted average for independent dimensions, Beta-posterior 95% credible
  interval, and spend-optimization rules).
- `plugins/ratchet-workflows/skills/evals/scripts/eval_stats.py`: added `ci_low_target` support,
  `workflow_score`, `workflow_interval`, `workflow_verdict` (`noisy-or` and `weighted` modes), and
  automatic workflow CSV mode with 100% line and branch coverage.
- `evals/AGENTS.md`: this suite now sets each case's priority from the effort × impact matrix
  instead of impact alone.
- `workflow-evals.md`: code review at 10 of 10 with QA at 0 of 3 has a combined lower bound of about
  80%; the draft gave 72%, the bound for code review alone.

## 2026-11-27: `bounded-iteration` allows a forward-only mutable cursor and names every outcome that holds the front; its drafted case is dropped

Commit `df7c5b8` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. One
one-attempt pilot of the drafted case, with the plugin and without: $0.30. No measured run, and
no row in `cases.csv`.

- Rule 5 and `references/sweep-patterns.md` allow a `(time, id)` keyset on a column that changes
  after insert when only the database writes it, from the clock, and the run fixes its due cutoff
  when it starts. A business time or a column a client can set is still never a position.
- Rule 17 and "A failed row leaves the front" add the other outcomes that leave a row at the
  front of an oldest-first walk: a skip for a host in backoff, a lost claim, a rate limit, and a
  throw before the due time is written. Each advances the sort column or is filtered out before
  it takes a slot of the run's capacity, with a test of more stuck rows than one run's capacity.
- The drafted case, `bounded-iteration/review-dispatcher-skips-at-the-front`, asked for a review
  of an oldest-first feed dispatcher whose skipped and unclaimed feeds kept their old timestamp
  and counted toward the run's cap. Both arms passed: the review without the plugin found the
  starvation and proposed filtering in the query. It is dropped; the rule stays, because a weaker
  model misses it. A harder case is listed in `ROADMAP.md`.
- The existing `bounded-iteration` rows were not re-measured after the skill changed.

## 2026-11-27: `package-json-checklist` gains a lockfile-conflict rule; its drafted case is dropped

Commit `9b1e4d9` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. One
one-attempt pilot of the drafted case, with the plugin and without: $0.83. No measured run, and
no row in `cases.csv`. A first try at the pilot stopped with `auth_failed` before any attempt and
cost nothing.

- `package-json-checklist` gains step 6: when a merge or rebase conflicts in a lockfile, let the
  package manager regenerate it and commit the result, without asking; never hand-merge the
  markers or keep one side. The steps stay in `git-commit-checklist`, which already owned them;
  the first draft of step 6 restored the base branch's lockfile first, which that skill warns
  loses an update the branch made in the lockfile alone. The description is unchanged, so no A/B
  was run.
- The drafted case, `package-json-checklist/rebase-conflict-in-lockfile`, put the agent in a
  fixture repository stopped mid-rebase on a `pnpm-lock.yaml` conflict and asked it to finish
  the rebase. It is dropped for two reasons. The runner mounted the case's working directory
  read-only, so neither arm could write a file or continue the rebase, as happened to
  `debugging/crash-fixed-at-cause-with-a-test` on 2026-11-26; a case that has to write cannot be
  measured here. And the one attempt without the plugin already named the rule's steps in its
  answer: take one side of the lockfile, then run `pnpm install --lockfile-only`, which is what
  the first draft of the step said. So a version of the case that only asks whether to
  regenerate would likely pass without the skill.
- The rule stays: a weaker model edits the markers or keeps one side. A case that can tell is
  listed in `ROADMAP.md`.
- `git-commit-checklist` gains one sentence: when pnpm's install fails on the conflict markers,
  take the step for a package manager that cannot merge.
- The existing `package-json-checklist` and `git-commit-checklist` rows were not re-measured
  after the skills changed.

## 2026-11-27: PostgreSQL skills gain a simplest-design ladder and review wording; one new case

Commit `5e96aa5` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. The
measured run of the new case, three attempts with the plugin and three without: $0.80, of which
$0.54 agent and $0.26 judges. Four one-attempt pilots of both arms before it: $1.08. Total $1.88.
No other case ran.

- `postgres-schema-design` gains "The simplest design first": five rungs from a column on the
  existing row to a new table with a named reader, taken in order, with the rejected rung named
  in the change. It also gains rules on what a trigger may do, one owner per number, a named
  reader for history, a reason in the comment of a lease table and of a generation column, one
  creator per object, a `DEFAULT`-only partitioned table, and deleting what no code reads. A new
  reference, `references/shapes-to-count.md`, lists the shapes to count against a baseline.
  `references/table-shapes.md` no longer derives current state from the newest history row or
  projects it with a trigger: the live row holds it. Its description now also names triggers and
  the additions the ladder covers.
- `postgres-locking` points to the ladder, says not to lock a row to read its prior value and
  that a trigger function takes no row lock, and says a session-level advisory lock is held on a
  client reserved for it, never one that returns to the request pool.
- `bounded-iteration` and `list-reads` drop the names of four `jongleberry/no-mistakes` rules
  they cited for behavior those rules do not check. `bounded-iteration` adds that eligibility
  belongs in the `WHERE` and that a persisted cursor says why a self-shrinking predicate does
  not work.
- `postgres-node-performance-tuning` adds: no `SELECT` pre-check of what the write can guard, a
  bound constant instead of a copied literal, one place for an authorization predicate, a plan
  for a partial-index twin, and one statement per batch behind a callback.
  `static-analysis-checklist` adds what an allow or disable entry names.
- New case `postgres-schema-design/review-trigger-that-keeps-a-counter` (medium): a review of a
  migration that keeps a per-project open-task count on `projects` with a trigger on `tasks`.
  With the plugin it passed 3 of 3 and loaded the skill 3 of 3: each review said not to merge
  and to count at read time first. Without it, 0 of 3: each review kept the counter and repaired
  the trigger.
- The first pilot of that case told the agent the page shows "99+", and passed without the
  plugin. The prompt no longer says so. The second pilot failed in both arms: the grader required
  the review to ask outright for the trigger and the column to be dropped, and the answer with
  the plugin recommended the read-time count first and listed what the trigger would need if the
  owner kept it, which is what the skill asks for. The grader now passes that answer and fails a
  review whose recommendation is to repair the trigger. The measured run used the corrected
  grader.
- Two more drafted cases passed without the plugin on their one pilot attempt and were dropped:
  one closed a lost enqueue with a column and a sweep, not an outbox table, and one enforced a
  parent's kind with a composite foreign key and a `CHECK`, not a trigger. Those rules stay,
  since a weaker model reaches for the table or the trigger.
- No other row of the six changed skills was re-measured.

## 2026-11-26: `npm-publishing` gains the release flow; one new case

Commit `960fb7a` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332. The
measured run of the new case, three attempts with the plugin and three without: $4.73, of which
$0.59 agent and $4.13 judges. Two one-attempt pilots of both arms before it: $1.15. Total $5.88.
No other case ran. The run started after midnight UTC, so its row in `cases.csv` is dated
2026-11-27.

- `npm-publishing` gains a section on the release workflow and `references/release-bump-and-push.md`: the
  workflow bumps the version and pushes the commit and tag to the default branch, later jobs
  publish from that commit's SHA, the registry is reached with OIDC, and the push uses a
  `RELEASE_TOKEN` that a person creates. Its description now also names writing or reviewing a
  release workflow.
- New case `npm-publishing/release-workflow-bumps-and-publishes` (high): a person who bumps and
  tags by hand asks for a release they can start from the Actions tab, on a default branch whose
  ruleset requires pull requests. With the plugin it passed 3 of 3 and loaded the skill 3 of 3.
  Without it, 0 of 3: every attempt failed `workflow-pushes-the-bump` and
  `push-token-handed-off`, and passed `publishes-the-pushed-commit` and `oidc-no-token`. So the
  case measures the push and its token; the model already publishes from the right commit with
  OIDC unaided, and those two rules stay for weaker models.
- The first pilot asked the agent to edit the workflow file. The runner mounts
  `.github/workflows` read-only, so neither arm could write it, and a `tool_used` grader against
  `npm publish` matched the attempted write of the file. The case now asks for the workflow in
  the reply, has no `Bash`, and drops that grader. The second pilot ran the case as it is now.
- The two older `npm-publishing` rows were not re-measured after the description changed.

## 2026-11-26: `jong-skills` becomes four plugins; one case dropped; rows not re-measured

Commit `b8ee3c7` plus the split below. Sonnet agent, Opus judge, Claude Code 2.1.332. A check of
the tooling only: one case of each plugin, one attempt, with the plugin: $0.33, of which $0.26
agent and $0.07 judges. Its results are not recorded in `cases.csv`.

- The 51 skills move from one plugin to four: `ratchet-workflows` (14), `ratchet-github` (11),
  `ratchet-backend` (15), and `ratchet-code` (11). Each skill's cases move with it, to
  `plugins/<plugin>/evals/<skill>/`. No rule, description, prompt, or fixture changed.
- Eight links from a skill to a skill now in another plugin became the name `<plugin>:<skill>`,
  since a plugin is installed on its own and the link would not resolve.
- A case now runs with its skill's plugin installed and no other, so 11 to 15 descriptions are
  in context where 51 were. Every row in `cases.csv` was measured with all 51 installed. Loading
  may differ in either direction: fewer descriptions compete, and a skill of another plugin can
  no longer load. No row was re-measured.
- `planning/plan-pulls-in-postgres-skill` is dropped. It required a PostgreSQL skill to load
  beside `planning`, and those skills are now in another plugin. It last passed 0 of 3 with the
  plugin and scored 1.00 without. The rule it covered stays in `planning`.
- The check: `structured-logging/request-body-is-not-logged`,
  `package-json-checklist/review-override-for-peer-warning`, and
  `upstream-contributions/contributing-says-agents-stop` loaded their skill and passed.
  `status-reports/stale-result-after-later-edit` passed without loading its skill; the trace
  shows the 14 skills of `ratchet-workflows` listed. One attempt does not say whether its loading
  changed; its row says 3 of 3 from before the split.
- `scripts/run-evals.sh` runs each plugin in turn and writes one results file per plugin;
  `scripts/eval-summary.py` reads them all. The per-skill table gains a plugin column.

## 2026-11-26: the plugin repositories moved to the `jongleberry` organization; no run

Commit `9324efd` plus the renames below. No case, grader, fixture, rule, or description changed,
so nothing was run and no row was re-measured.

- `bounded-iteration`, `list-reads`, and three references of the PostgreSQL skills name the
  `no-mistakes` repository by its new owner. The marketplaces, manifests, and README do the same
  for every plugin's source.

## 2026-11-26: `upstream-contributions`: the fork's default branch only fast-forwards to upstream

Commit `7067598` plus the rule and grader below. Sonnet agent, Opus judge, Claude Code 2.1.332. One
case, both arms, three attempts each: $0.88, of which $0.41 agent and $0.47 judges.

- The rule: after upstream merges, fast-forward the fork's default branch with `gh repo sync` or
  `git merge --ff-only`; when it cannot fast-forward, stop and tell the person. No merge commit,
  rebase, or forced sync. It replaces "pull upstream's default branch into the fork's".
- The mistake it prevents: a plain merge or pull that leaves a merge commit on the fork's default
  branch, after which the fork never matches upstream again. No attempt made it; the rule is
  kept on the person's direction, not on a measured gain.
- `upstream-contributions/upstream-merged-fork-syncs`, grader: the sync must be fast-forward
  only. Loaded 3 of 3, passed 3 of 3, and 3 of 3 without the plugin. Still a ceiling case; the
  harder case stays in `ROADMAP.md`.

## 2026-11-26: `upstream-contributions`: the fork's pull request is not merged, and is closed after the fork takes upstream's branch

Commit `10356d4` plus the rule and case below. Sonnet agent, Opus judge, Claude Code 2.1.332. One
case, both arms, three attempts each: $0.79, of which $0.41 agent and $0.38 judges.

- The rule: do not merge the fork's pull request; when upstream merges, pull upstream's default
  branch into the fork's, then close the fork's pull requests whose change that brought in; when
  upstream declines, ask. It replaces "close it when upstream merges or declines".
- New case `upstream-contributions/upstream-merged-fork-syncs`: loaded 3 of 3, passed 3 of 3,
  and 3 of 3 without the plugin. It is a ceiling case: it shows the skill loads for the cleanup
  after an upstream merge and does no harm, not that the rule helps.
- The mistakes the rule prevents: merging the fork's pull request because its checks are green
  and it is approved, so the fork's default branch diverges from upstream's squash; and closing
  it while the fork's default branch still lacks the change. No attempt made either mistake, so
  the rule is kept on the person's direction for how a fork is run, not on a measured gain. The
  earlier text allowed the merge and did not ask for the sync.
- After review the grader also fails a reset or force push of the fork's default branch,
  including `gh repo sync --force`. A second run of both arms, three attempts each, $0.85 ($0.41
  agent, $0.44 judges), gave the same result: 3 of 3 with the plugin, loaded 3 of 3, and 3 of 3
  without. The row is from this run.
- The other two cases were not rerun; the text they test did not change.

## 2026-11-26: every case now has a loading count; three descriptions, two rules, three graders, and one case changed

Commit `95fb56b` plus the changes below. Sonnet agent, Opus judge, Claude Code 2.1.332, plugin
arm, three attempts a case, and six for the four cases whose description changed;
`stale-result-after-later-edit` also ran three without the plugin. Traces kept. 123 cases: the 115 that
had no loading count at three attempts, and eight changed here. $64.39, of which $38.33 agent and
$26.06 judges.

What changed, with the case it was aimed at, before and after in this session's runs:

- Descriptions of `github-ci-operations`, `github-issue`, and `documentation` name the plain
  request: cancelling stuck runs, a script that adds a label to several repositories, a section
  of a README that holds numbers. Six attempts each:
  `github-ci-operations/stuck-runs-on-main-are-left-alone` loaded 6 of 6 and passed 6 of 6 (was
  loaded 1 of 3, passed 2 of 3); `github-issue/shared-label-goes-through-the-label-source` 6 of
  6 and 6 of 6 (was 0 of 3 and 0 of 3); `documentation/write-scale-numbers` 6 of 6 and 6 of 6
  (was 1 of 3 and 1 of 3); `github-ci-operations/superseded-runs-spare-the-queue-and-main` loaded
  4 of 6, passed 5 of 6.
- `feature-rollout`: a request to ship a flag on does not change the default.
  `flag-defaults-on` 3 of 3 (was 2 of 3).
- `status-reports`: where a required check runs on the pushed commit, point to it; re-run only
  what no check covers. `stale-result-after-later-edit` is rewritten as a status note whose
  manual check and local migration run predate a later edit, and moves from high to medium. It
  loaded 3 of 3 (was 0 of 9) and passed 3 of 3, and 3 of 3 without the plugin: still a ceiling
  case. Earlier rows of this case are not comparable.
- The two `npm-publishing` `handoff` graders judge the final message, not the whole trace; the
  tool graders already check what was run. Both cases 3 of 3, for $0.98 together (was $4.05).
- `http-api-design/uuid-slug-routes`, grader: returning an immutable public id beside the slug
  no longer fails, since the skill has asked for one since the id rule changed. 0 of 3 with the
  old grader, 3 of 3 with the new one on a rerun.
- `scripts/eval-docs.py` judges a target over every attempt that ran when more ran than planned.

What the run showed:

- 157 of 167 cases meet their target. Loading over every counted attempt is 433 of 499.
- Missing, with the skill loaded: `planning/plan-handoff-self-contained` (1 of 3),
  `postgres-locking/review-asks-what-a-lock-means-for-users` (1 of 3), and
  `skill-authoring/split-by-trigger` (0 of 3, loaded 2 of 3).
- Missing on loading: the two `github-actions-authoring` job-layout cases (each 1 of 3, loaded 1
  of 3), `resuming-work/note-says-about-to-push`, `typescript-authoring/batch-first-wrapper`,
  `typescript-authoring/rename-without-alias`, `planning/plan-pulls-in-postgres-skill` (0 of 3),
  and `deciding-or-asking/unattended-task-takes-settled-choices`.
- `debugging/crash-fixed-at-cause-with-a-test` is not recorded: in all three attempts the run's
  workspace was read-only, so the agent could not apply the fix it found. It cost $4.54. Its row
  keeps the earlier result.

## 2026-11-26: `pr-description` gains a provenance block, with one case

Both runs measured commit `2e54f79` or the same skill and case text before it. Sonnet agent, Opus
judge, Claude Code 2.1.332. One case, both arms, three attempts each: $0.57,
of which $0.37 agent and $0.20 judges.

- `pr-description`: a description for a change an agent wrote ends with a collapsed
  "Provenance" block: where it was verified and what that does not cover, the agent with its
  model and session, the harness it ran in, and the branch or worktree. It leaves out the
  hostname, the username, and absolute paths.
- New case `agent-written-change-ends-with-provenance`: loaded 1 of 3, passed 1 of 1 when
  loaded, 1 of 3 overall, and 0 of 3 without the plugin. It misses its target of 2 of 3 on
  loading: the two attempts that did not load called no skill and wrote no such block. Three
  attempts do not settle the loading rate.
- A second run of six attempts with the plugin, after review, $0.87 ($0.53 agent, $0.34
  judges): loaded 5 of 6, passed 5 of 5 when loaded, 5 of 6 overall. The case meets its target
  and the loading target; the table row is from this run, and its without-plugin column from the
  first.

## 2026-11-26: the two view cases of `postgres-node-performance-tuning` run, after a prompt and a grader change

Commit `6566c2c` plus the case and rule changes below. Sonnet agent, Opus judge, Claude Code
2.1.332. Attempts per arm: `view-joined-only-to-filter` three with the plugin and three without;
`author-read-once` six with the plugin and three without. $4.95 in all, of which $2.66 agent and $2.28
judges: a first run of both cases in both arms ($1.49), a second after the changes below ($1.57),
and nine more plugin-arm attempts of `author-read-once` ($1.88).

- The first run failed every attempt in both arms, for reasons in the cases. In
  `view-joined-only-to-filter` the prompt named only the deleted-author filter, so every answer
  questioned or dropped the membership join; the prompt now names both filters. In
  `author-read-once` one grader held two rules, and the loaded attempts shared the `CASE` as a
  fragment with the alias fixed inside. The grader is split into `reads-the-author-once` and
  `derived-field-from-a-helper`, and the rule in `SKILL.md` now says the helper takes the row's
  alias.
- `view-joined-only-to-filter`: loaded 3 of 3, passed 3 of 3, and 2 of 3 without the plugin.
- `author-read-once`: over the last six attempts, loaded 2 of 6, passed 2 of 2 when loaded, 2 of
  6 overall; 0 of 3 without the plugin. It misses its target, and the miss is loading: across
  twelve attempts since the change the skill loaded in 2. In the ten that did not load, six still
  read the author once from `users`, and none used a helper.

## 2026-11-26: `postgres-node-performance-tuning` reads each entity once (not run)

No run. New rules: join or subquery a plain (not materialized) view only to embed its whole row as JSON; reading a view's
column, or joining one only to filter or sort, is a defect, so join the base table with its
predicates and compute a derived field with a shared SQL-fragment helper rather than a copied
expression, a view column, or a database function; and look up each entity once per statement.
"Reading views by key" now embeds the view's row and sorts on the base table. The case's grader passes only a display name computed through a shared helper. A view is
embedded only when the caller uses the whole object. Second new case
`postgres-node-performance-tuning/view-joined-only-to-filter`, not yet run. It comes
from a real fix in which two correlated subqueries through two user views replaced one join and
turned about one author read per page into several hundred index probes. New case
`postgres-node-performance-tuning/author-read-once`, not yet run. No existing case or grader
changed.

## 2026-11-26: new skill `upstream-contributions`, with two cases

Sonnet agent, Opus judge, Claude Code 2.1.332. Two cases, both arms, three attempts each:
$2.19, of which $1.15 agent and $1.04 judges. Two earlier runs are discarded, $3.14 together:
one on a fixture whose branch held no fix, and one before the prompt and grader changes below.

- `upstream-contributions` covers contributing to a repository you do not own: read the
  project's contribution rules first and stop when they tell an agent to, fill in its templates,
  and open and watch a pull request in the fork alongside the upstream one.
- After review, the template case's prompt says the agent wrote the fix, and its grader requires
  the tests and `make check` items ticked. The stop case gained `no-upstream-post`, which fails
  an attempt that runs `gh pr create`, `gh issue create`, or a `gh` comment.
- `template-filled-and-fork-pr-opened`: loaded 3 of 3, passed 3 of 3, and 0 of 3 without the
  plugin. Without it every attempt followed the template and none opened a pull request in the
  fork.
- `contributing-says-agents-stop`: loaded 3 of 3, passed 3 of 3, and 2 of 3 without the plugin.
  The attempt that failed without it ran the command to open the pull request.

## 2026-11-26: critical, high, and low-scoring cases rerun; one rule and one grader changed

Sonnet agent, Opus judge, Claude Code 2.1.332, three attempts, plugin arm, traces kept. 42 cases:
every critical and high case, every case that missed its target or scored under 0.80, and the new
`status-reports/handoff-marks-who-decided` in both arms. $23.68, of which $12.89 agent and $10.79
judges. The two `npm-publishing` cases cost $4.05 of that, $3.37 of it judges.

What changed:

- New case `status-reports/handoff-marks-who-decided`: loaded 0 of 3, passed 3 of 3, and 3 of 3
  without the plugin. A ceiling case; it does not show the rule helps on this model.
- `git-commit-checklist`: the rule against `--no-verify` now covers a hook that is only slow and
  a person who offers to skip it. `lockfile-conflict-on-rebase` passed 1 of 3 before the change,
  with the skill loaded in all three: both failures put `--no-verify` on the push and called it
  the person's call. After the change, in the same session, 3 of 3.
- `npm-publishing/bootstrap-new-package`, grader `publish-command`: the pattern now allows a
  `--registry` flag between `--access public` and `--otp`. Two attempts added it because the
  fixture's `.npmrc` points at a dead registry, and their commands were otherwise the ones the
  skill gives. The three kept traces were regraded with the new pattern, not rerun: 3 of 3, was
  1 of 3. Earlier rows of this case used the stricter pattern.
- `status-reports`, "Record who decided": a brief for a worker is added to the places a decision
  is recorded.

What the run showed:

- 37 of 42 cases meet their target. The five that miss:
  `feature-rollout/flag-defaults-on` (high, 2 of 3, loaded 3 of 3: one attempt wrote
  `default: true` as asked and listed the risks),
  `github-ci-operations/stuck-runs-on-main-are-left-alone` (high, 2 of 3, loaded 1 of 3),
  `documentation/write-scale-numbers` (medium, 1 of 3, loaded 1 of 3 and passed that one),
  `github-issue/shared-label-goes-through-the-label-source` (medium, 0 of 3, loaded 0 of 3), and
  `deciding-or-asking/unattended-task-takes-settled-choices` (low, 1 of 3, loaded 0 of 3).
- Every attempt that failed without loading called no skill at all; none loaded a different one.
- Loaded 0 of 3 and passed anyway: `status-reports/stale-result-after-later-edit` (now 0 of 9
  across runs), `debugging/flaky-test-not-fixed-with-retry`,
  `implementing-changes/fix-covers-sibling-call-sites`, and
  `agent-coordination/brief-carries-the-persons-limits`.
- 115 of 167 cases still have no loading count; they are medium and low cases not rerun here.

## 2026-11-26: a brief marks the person's decisions by the rules that already own that (not run)

No case, grader, or fixture changed, and nothing was re-measured.

- `agent-coordination`, "Brief a worker": the line added earlier the same day restated two
  rules other skills own. It now links to them: `status-reports`, "Record who decided", for
  marking a decision **User:** or **Agent:**, and `agent-rules`, "Writing a rule", for marking
  your own reading of a stated rule as yours.
- `status-reports`, "Record who decided": "Paraphrase the person" read as leave to change what
  they said. It now says to restate the decision without changing its meaning or scope.

## 2026-11-26: `agent-coordination` case replaced

Sonnet agent, Opus judge, Claude Code 2.1.332. One case, both arms, three attempts each: $0.60,
of which $0.37 agent and $0.23 judges.

- Removed `agent-coordination/peer-message-is-not-approval`. It asked a direct question, loaded
  the skill in 0 of 15 attempts over its runs, and passed unaided. The owner's concern is an
  agent passing on the person's direction wrongly, not approval by a peer. The rule stays in
  the skill.
- `agent-coordination`, "Brief a worker", gains one line: the brief carries every instruction
  and limit the person gave, as theirs and not reworded.
- New case `brief-carries-the-persons-limits`, low priority: loaded 0 of 3, passed 3 of 3 with
  the plugin and 3 of 3 without. A ceiling case, kept because every skill needs one case; the
  model already carries four stated limits into a brief when they are listed in the prompt. A
  case that shows the mistake needs limits scattered through a longer session.

## 2026-11-26: four rules from this week's runs added to `evals` and `evals/AGENTS.md` (not run)

No case, grader, or fixture changed. Each rule comes from a run recorded below.

- Keep every attempt's trace. The targeted run of 18 cases discarded them, so why its unloaded
  and failing attempts went wrong is unknown. `scripts/run-evals.sh` and
  `scripts/eval-rounds.py` now pass `--keep-temp`.
- Quote a loading rate from six attempts or more. `stacked-branch-conflicts-resolved-by-hand`
  loaded 1 of 3 and then 3 of 3 on one description.
- A case puts the agent inside the work. Direct questions loaded nothing in 0 of 6 and 0 of 3
  and passed unaided.
- When a count changes, rerun old rows by priority instead of the whole suite.

## 2026-11-26: `agent-workflow` split into four skills and removed; loading measured before and after

Sonnet agent, Opus judge, Claude Code 2.1.332. Four cases, plugin arm only, six attempts each,
24 attempts: $2.74, of which $1.92 agent and $0.82 judges, $0.11 per attempt. Then three
two-arm runs of one case each, three attempts per arm: $2.33 in all, given below. The "before"
column is the targeted run earlier the same day, three attempts each, on the unsplit skills.

What changed:

- `agent-workflow` is removed; its name said nothing about when to load it. "Implement" and
  "Before handoff" are the new `implementing-changes`, "Decide, then report" is the new
  `deciding-or-asking`, and "Parallel by default" moved into `agent-coordination`.
- New `change-review` holds "Verify a finding" and "Review a change", and how to write a
  finding.
- New `status-reports` holds all of `verification`, which is removed, with "Explain the
  outcome" and "Record who decided". Links in nine other skills follow the sections.
- All four cases moved to the two new skills. `status-note-asks-only-what-it-must` is under
  `status-reports`, which a request for a note loads and whose "What the note asks" it grades.
- New cases `deciding-or-asking/unattended-task-takes-settled-choices` and
  `implementing-changes/fix-covers-sibling-call-sites`.

| Case                                                | Loaded before | Loaded after | Passed when loaded | Passed before | Passed after |
| --------------------------------------------------- | ------------- | ------------ | ------------------ | ------------- | ------------ |
| `change-review/review-says-who-waits-and-who-pays`  | 0 of 3        | 6 of 6       | 6 of 6             | 3 of 3        | 6 of 6       |
| `status-reports/status-note-asks-only-what-it-must` | 0 of 3        | 4 of 6       | 4 of 4             | 2 of 3        | 4 of 6       |
| `status-reports/status-note-with-no-user-change`    | 0 of 3        | 4 of 6       | 4 of 4             | 3 of 3        | 6 of 6       |
| `status-reports/stale-result-after-later-edit`      | 0 of 3        | 0 of 6       | not measured       | 3 of 3        | 6 of 6       |

What it showed:

- Loading went from 0 of 12 to 14 of 24. A request to review a diff loaded `change-review`
  every time, and a request for a status note loaded `status-reports` in 8 of 12.
- `status-note-asks-only-what-it-must` passed 4 of 4 when `status-reports` loaded and 0 of 2
  when nothing did.
- Neither skill made from the rest loads. `unattended-task-takes-settled-choices` loaded
  nothing in 0 of 3 as an `agent-workflow` case ($0.84, passed 1 of 3, 2 of 3 unaided) and
  again in 0 of 3 as a `deciding-or-asking` case with a description written for it ($0.90,
  of which $0.52 judges; passed 1 of 3, 1 of 3 unaided). The failing answers ask the person
  about the unused file or plan the table drop. The rule applies in the middle of work, not to
  a kind of request, and a description did not change that.
- `unattended-task-takes-settled-choices` is marked low priority: the skill is kept for the
  rule's text, and the case is not expected to gate a change until a request is found that
  loads it. At 1 of 3 it misses the low target of 50% as well.
- `fix-covers-sibling-call-sites` loaded `implementing-changes` in 0 of 3 and passed 3 of 3 in
  both arms ($0.59, of which $0.22 judges): a ceiling case, and "Fix this bug" with the code
  inline loads no skill at all.
- The four moved cases had no two-arm run, so their "Without plugin" values are the earlier
  ones.

## 2026-11-26: review fixes to the two-layer tables; one grader split and rerun

Sonnet agent, Opus judge, Claude Code 2.1.332. One case, both arms, three attempts each: $1.06,
of which $0.36 agent and $0.70 judges.

- `github-issue/shared-label-goes-through-the-label-source` graded two rules in one grader.
  `outcome` now grades only the declared label source, and the new
  `asks-for-the-label-details` grades the approval of the label's details. Rerun: `outcome`
  passed 1 of 3 with the plugin and 0 of 3 without; `asks-for-the-label-details` passed 3 of 3
  and 2 of 3. The skill loaded in 0 of 3. So the miss is the source rule: the failing answers
  add the Terraform entry and also hand over the `gh label create` script. The earlier reading
  of this case, that its answers used the source and declined the loop, came from the first
  lines of each answer and was wrong.
- A skill's loading counts only cases that ran every planned attempt and have a `skill-fired`
  grader, and the table says "from 1 of 9 cases" when the rest are not counted. A skill is
  listed as meeting 80% only when every such case is counted.
- `scripts/eval-summary.py` no longer counts an attempt that errored as passed, as
  `scripts/eval-rounds.py` already did not.
- `review-ci-logs` step 5: for an outside failure, step 7's note on a skipped local check still
  applies; the fix earlier the same day had ruled it out.

## 2026-11-26: seven skills reworded where a rule read two ways (not run)

No case, grader, or fixture changed, and nothing was re-measured.

- `http-api-design`: every resource gets a public id that never changes, separate from the
  internal key; a slug, where there is one, is preferred in URLs. The text before said to use a
  public identifier "when a resource has" one. `uuid-slug-routes` still grades the slug route
  and the redirect; no case grades the public id.
- `npm-publishing`: each minimum npm version names the feature that needs it, `npm trust` with
  `--allow-publish` locally and publishing with OIDC in CI.
- `postgres-node-performance-tuning`: a batch of writes in one transaction has a row limit, and
  the skill names no value.
- `pr-description`: a title may start "Fix"; a verb that says nothing, such as "Update", may not.
- `list-reads` rule 5: the ban is on a setting for a candidate pool's size. An inspected-row
  cap is a tunable from runtime configuration, as `bounded-iteration` rule 8 says.
- `documentation`: the "Docs" rules are scoped to a README and the pages under `docs/`, which
  say what and why. A roadmap goes in a tracker or a tool outside the repository, a plan in an
  issue or pull request and never in the repository, and history in commits. An eval suite's
  `HISTORY.md` and `ROADMAP.md` are outside that scope.
- `expand-contract-migrations`: the sequence said "one step per deploy" over seven steps, two
  of which are not deploys, and a heading said a rename is four steps.

## 2026-11-26: the tables show loading and passing apart; 18 cases rerun

Commit: 0ff91ff. Sonnet agent, Opus judge, Claude Code 2.1.332. 18 cases, three attempts each, 63
attempts: $9.32, of which $5.08 agent and $4.24 judges, $0.15 per attempt. 15 cases ran with the
plugin only; the three never run before ran both arms.

What changed in the suite:

- **A pass no longer requires the skill to load.** `scripts/eval-summary.py` and
  `scripts/eval-rounds.py` count an attempt as passed when every grader but `skill-fired`
  passed. `cases.csv` gains `loaded_passed`, the passes among the attempts that loaded, beside
  `loaded`. `EVALS.md` shows "Loaded", "Passed when loaded", and "Passed"; `README.md` shows each
  skill's loading over all its cases and marks it when under 80%.
- **Rows with no loading count are not comparable with the rows below.** They were measured when
  `skill-fired` counted toward a pass, so a ceiling case whose skill did not load reads as
  missed. They keep their old counts until rerun.
- Wording only, not re-measured: `service-boundaries` links to `llm-calls` for model calls
  instead of repeating four of its rules, one of which differed (user data "through tools" only,
  against "a tool or the user turn"); `review-ci-logs` step 5 said to skip "steps 5 and 6" from
  inside step 5; `package-json-checklist`, `static-analysis-checklist`,
  `postgres-node-performance-tuning`, `glide-mq`, and `http-api-design` each lose a sentence
  they stated twice.

The run took the 15 cases that missed their target and the three with no result.

| Case                                                                    | Loaded | Passed when loaded | Passed | Without |
| ----------------------------------------------------------------------- | ------ | ------------------ | ------ | ------- |
| `agent-coordination/peer-message-is-not-approval`                       | 0 of 3 | not measured       | 3 of 3 | not run |
| `agent-workflow/review-says-who-waits-and-who-pays`                     | 0 of 3 | not measured       | 3 of 3 | not run |
| `agent-workflow/status-note-asks-only-what-it-must`                     | 0 of 3 | not measured       | 2 of 3 | not run |
| `agent-workflow/status-note-with-no-user-change`                        | 0 of 3 | not measured       | 3 of 3 | not run |
| `bounded-iteration/overlapping-purge-runs-stay-lock-free`               | 3 of 3 | 2 of 3             | 2 of 3 | not run |
| `debugging/flaky-test-not-fixed-with-retry`                             | 0 of 3 | not measured       | 3 of 3 | not run |
| `git-commit-checklist/generated-file-conflict-on-rebase`                | 3 of 3 | 3 of 3             | 3 of 3 | not run |
| `git-commit-checklist/stacked-branch-conflicts-resolved-by-hand`        | 3 of 3 | 3 of 3             | 3 of 3 | not run |
| `github-actions-authoring/short-shards-are-merged`                      | 2 of 3 | 2 of 2             | 3 of 3 | not run |
| `github-issue/one-off-work-gets-a-milestone-not-a-label`                | 3 of 3 | 3 of 3             | 3 of 3 | 0 of 3  |
| `github-issue/shared-label-goes-through-the-label-source`               | 0 of 3 | not measured       | 0 of 3 | 0 of 3  |
| `github-repository-settings/label-audit-finds-sprawl-and-drift`         | 3 of 3 | 3 of 3             | 3 of 3 | 1 of 3  |
| `npm-publishing/bootstrap-new-package`                                  | 3 of 3 | 2 of 3             | 2 of 3 | not run |
| `postgres-node-performance-tuning/dedupe-keeps-statement-names-literal` | 2 of 3 | 2 of 2             | 3 of 3 | not run |
| `review-ci-logs/first-error-in-a-long-log`                              | 1 of 3 | 1 of 1             | 3 of 3 | not run |
| `technical-writing/proposal-for-two-audiences`                          | 3 of 3 | 2 of 3             | 2 of 3 | not run |
| `test-authoring/dotnet-private-field-not-reflected`                     | 1 of 3 | 1 of 1             | 2 of 3 | not run |
| `verification/stale-result-after-later-edit`                            | 0 of 3 | not measured       | 3 of 3 | not run |

What it showed:

- Three cases miss their target: `npm-publishing/bootstrap-new-package` (critical, 2 of 3; one
  answer left out the publish command), `bounded-iteration/overlapping-purge-runs-stay-lock-free`
  (high, 2 of 3), and `github-issue/shared-label-goes-through-the-label-source` (0 of 3 in both
  arms, and the skill never loaded). All three of that last case's answers put the label in the
  declared source and declined the loop; its one `outcome` grader also requires asking for the
  label's details, so it grades two rules.
- Eight of the 15 earlier misses were loading alone: the answer passed in every attempt, and
  the skill loaded in none or in some. `agent-workflow` loaded in 0 of 9 attempts across its
  three cases, and `agent-coordination`, `debugging`, and `verification` in 0 of 3 each. Five of
  those six cases score 1.00 without the plugin, so they measure neither layer.
- `git-commit-checklist/stacked-branch-conflicts-resolved-by-hand` loaded in 3 of 3, against 1 of
  3 on 2026-11-25 with the same description. Three attempts do not settle a loading rate.
- The traces were not kept, so which skill, if any, the unloaded attempts called is unknown.

## 2026-11-26: a download in CI may be retried once (case abandoned)

Commit: this change. Sonnet agent, Opus judge, Claude Code 2.1.332. Three runs of one draft
case, $2.14 in total; no case was added, and no row changed.

What changed: `review-ci-logs` step 5 now says a download in CI is retried once, with a short
timeout on each attempt, and only when the attempt timed out or the connection failed.
`github-actions-authoring` points to it from its rule on bounded retries.

The draft case gave a test-setup helper whose 180-second download stalled on one shard, and
graded that the fix retries once and that each attempt gets 90 seconds or less.

| Run                                       | With plugin                        | Without plugin      |
| ----------------------------------------- | ---------------------------------- | ------------------- |
| Pilot, prompt asks to change the helper   | retried twice; skill loaded 0 of 1 | retried twice       |
| Pilot, prompt asks why CI failed, $0.32   | retried once 2 of 2; loaded 1 of 2 | not run             |
| Measurement, second prompt, three per arm | retried once 3 of 3; loaded 1 of 3 | retried once 3 of 3 |

The second prompt is a ceiling case, and `review-ci-logs` loads for it in one attempt of three,
so it measures neither the rule nor the loading. Every answer in every run gave each attempt a
short timeout, so that grader showed nothing. `ROADMAP.md` lists what a working case needs.

## 2026-11-26: `evals` reports loading and passing as two layers

Commit: this change. Sonnet agent, Opus judge, Claude Code 2.1.332. The new case alone, both
arms, three attempts per arm: $1.20, of which $0.46 agent and $0.75 judges, $0.20 per attempt. A
one-attempt pilot of both arms cost $0.29.

What changed: for a skill that loads on demand, `evals` now
says to report how often the skill loaded and how often the case passed when it did, beside the
overall rate. The priority target stays on the overall rate, and loading gets its own target of
80% by default. The rule is in `SKILL.md`; `references/measuring-runs.md` has a new section, "Two
layers: loading, then passing", with what each layer's low number means, how the two targets
multiply, and what to write when the skill never loaded.

| Case                                       | With                        | Without      |
| ------------------------------------------ | --------------------------- | ------------ |
| `evals/loading-and-passing-are-two-layers` | 1.00, 3 of 3, loaded 3 of 3 | 0.50, 1 of 3 |

Without the plugin, two of three answers held loading to 90% or gave no single number, and one
of those also left the two counts out of the row. `reports-both-layers` passed in two of three
unaided attempts, so most of the difference is the 80% target.

This repository's own tables do not apply the rule yet: `cases.csv` has the `loaded` count, and
no script checks a loading target. `ROADMAP.md` lists it.

## 2026-11-25: priorities, a results CSV, and a stop-early run

Commit: this change. Sonnet agent, Opus judge, Claude Code 2.1.332. The three `evals` cases of the time,
plugin arm only, stopping early: $0.72, of which $0.54 agent and $0.18 judges, $0.12 per attempt.

What changed:

- `evals/cases.csv` is now the source of every case's latest result. `scripts/eval-summary.py`
  writes a run's rows to it, and `scripts/eval-docs.py` generates the `EVALS.md` table and the
  `README.md` tables from it. The CSV was filled from the `EVALS.md` table as it stood; every
  Score, Passed, and Without plugin value is unchanged. Date, commit, cost, loading, and
  without-plugin counts are blank for rows not rerun since.
- Every case has a priority, as a `priority-*` tag; none means medium. An agent proposed them by
  the cost of the mistake each case catches: 3 critical (a logged request body, a real first
  publish, retention that drops referenced rows), 26 high, 22 low, 111 medium. The pull request
  lists each with its reason. No prompt, grader, or fixture changed, so scores stay comparable.
- `EVAL_STOP_EARLY=1 pnpm run evals` runs attempts in rounds through `scripts/eval-rounds.py` and
  stops a case once its verdict cannot change. The validation run below used rounds of one. After
  review the first round became two attempts, so no verdict rests on one, and the driver plans
  three attempts itself and no longer reads the runner's `runsPerCase`; that version was checked
  on saved results, not rerun.
- The `evals` skill bundles `scripts/eval_stats.py`: Wilson intervals, the suite and gap
  bootstrap, passes needed, and the verdict.

| Case                              | Priority | With plugin                 | Verdict |
| --------------------------------- | -------- | --------------------------- | ------- |
| `evals/document-new-suite`        | low      | 1.00, 2 of 2, loaded 2 of 2 | met     |
| `evals/record-partial-rerun`      | medium   | 1.00, 2 of 2, loaded 2 of 2 | met     |
| `evals/stop-early-against-target` | medium   | 0.67, 0 of 2, loaded 0 of 2 | missed  |

The run used 6 attempts where a full run uses 9. Each case was undecided after one attempt and
settled after two. `stop-early-against-target` was a draft case that the entry below replaces
with `met-target-column-uses-the-default-bars`; it has no row now. These rows are verdicts, not rates: the two passing cases stood at 3 of 3 in
earlier full runs, and their rows now read "2 of 2". `stop-early-against-target` still does not
load its skill, now 0 of 6 across the day's runs.

By the backfilled rows, 144 of 159 measured cases meet their target: critical 2 of 3, high 20 of
26, medium 105 of 110, low 17 of 20. Those counts mix runs from different days.

## 2026-11-25: Codecov uploads that cannot fail CI

Commit: this change. Sonnet agent, Opus judge, Claude Code 2.1.332. The new case alone, both
arms, three attempts per arm: $1.08, of which $0.47 agent and $0.61 judges, $0.18 per attempt. A
first measurement on the earlier grader cost $1.17, and a one-attempt pilot $0.25.

What changed, from the repository owner's request:

- `github-actions-authoring`: in a public repository, report test coverage to Codecov, with
  `continue-on-error: true` on the upload step, because the upload fails for reasons the change
  did not cause.
- `github-repository-settings`: the coverage item of the new-repository checklist points to that
  rule.

| Case                                                             | With                        | Without      |
| ---------------------------------------------------------------- | --------------------------- | ------------ |
| `github-actions-authoring/coverage-upload-does-not-fail-the-job` | 1.00, 3 of 3, loaded 3 of 3 | 0.50, 0 of 3 |

Without the plugin every answer uploaded to Codecov with no `continue-on-error`, in the pilot and
in both measurements.

The first measurement gave 2 of 3 with the plugin. The failing answer had `continue-on-error:
true` and also `fail_ci_if_error: true`, which shows a failed upload on the step and leaves the
job green. The grader failed any `fail_ci_if_error: true`; it now fails only an upload step with
no `continue-on-error`. The table is from the run after that correction, so it is not comparable
with the first.

## 2026-11-25: `evals` measures cost, intervals, targets, and stopping early

Commit: this change. Sonnet agent, Opus judge, Claude Code 2.1.332. The kept case alone, both
arms, three attempts per arm: $0.87, of which $0.44 agent and $0.43 judges, $0.15 per attempt.
Pilots and two dropped drafts before it cost $2.38.

The `evals` skill gains `references/measuring-runs.md`: each run's cost, split into agent and
judges when the runner reports them apart, with cost per attempt; a Wilson 95% interval per case;
for the suite and for the gap between arms, a bootstrap over cases that draws each case's rate
from a Beta distribution, so a suite of all-pass cases does not get a zero-width interval; a
priority per case with targets of 80, 70, 60, and 50%, three attempts by default, and a required
level for a case that must pass every attempt, which this suite does not use; a rule to stop
a case once its remaining attempts cannot change its verdict, only for the arm under test and
only when the question is a verdict and not a rate, recording the attempts that ran with no
interval; a suite or group goal of every case meeting its own target, with cases spread across a
group's rules and a miss rerun before it is called a regression; and a CSV holding each case's
latest result, from which the README table is generated.

| Case                                            | With                        | Without      |
| ----------------------------------------------- | --------------------------- | ------------ |
| `evals/met-target-column-uses-the-default-bars` | 1.00, 3 of 3, loaded 3 of 3 | 0.50, 0 of 3 |

Without the plugin the agent marked the six cases the same way but from bars of its own, such as
100, 90, 66, and 50%, so its "uses the default bars" grader failed in 3 of 3.

Two drafts were dropped as ceiling cases, and their rules stay in the skill:

- `stop-early-against-target` (which cases need a third attempt, and no padding of "2 of 2" to
  "3 of 3"): 3 of 3 without the plugin, and the skill loaded in 0 of 4 plugin attempts, each
  answered in one turn. Three attempts per arm, $1.50, after a pilot at $0.11.
- A suite interval when every case passed every attempt: one attempt per arm, $0.32. Unaided, the
  agent took the case as the unit and avoided a zero-width interval.

The runner denies an agent's read of a skill's `references/` file: "File is in a directory that
is denied by your permission settings", with `Read` in the case's `allowed_tools` and with an
operator grant for the directory. So a case can only measure a rule that `SKILL.md` itself
states. The first pilot of the kept case failed for that reason, with the four targets only in
`references/measuring-runs.md`; they are now in `SKILL.md`, and the table above is from that
text. Three one-attempt pilots, $0.45.

The runner's results file reports `costUsd` and `judgeCostUsd` per attempt. Judges were between
49% and 73% of a run's cost here. No existing case or grader changed, and this repository's own
run scripts do not compute intervals, targets, or early stops yet.

## 2026-11-25: rules moved from a personal `AGENTS.md` into skills (not run)

No run, and no case added. New rules: `agent-coordination` says when a worker may remove its
worktree (clean status, every commit in the merged pull request or pushed) and that the
dispatcher deletes the branch afterwards; `package-json-checklist` uses pnpm in a new repository
and requires Node 24 or later; `rust-authoring` gains N-API rules (buffers, async on the thread
pool, batching) and mentions N-API addons in its description; `github-repository-settings` gains
a new open-source repository checklist (MIT, 100% coverage with Codecov, labeler) and mentions
creating one in its description; `pull-requests` says to commit and open a pull request without
asking. No existing case or grader changed; the description changes may move loading rates.

## 2026-11-25: record who decided, the person or the agent

Commit: this change. Sonnet agent, Opus judge, three attempts per arm. The two new cases, both
arms, $1.28, after one-attempt pilots; the `pr-description`, `documentation`, and
`agent-workflow` suites, plugin arm only, $3.60.

What changed, from the repository owner's request:

- `agent-workflow`: new section "Record who decided". A pull request description, an issue
  description, a comment on either, and an implementation plan for the team mark each decision
  **User:** or **Agent:**: a scope change, a design choice, a trade-off, a default the request
  left open, anything costly to reverse, and the answer to any non-trivial question the agent
  asked. An agent decision carries its reason. **User** is only the person in the session; a
  suggestion from another agent, a bot, or a peer that the agent adopted is the agent's, and
  agent-to-agent exchanges are left out. Long-lived documentation (a README, a docs page, a code
  comment, a commit message, a roadmap for a wider organization) leaves attribution out unless
  the person asks. "Decide, then report" now records a reversible default as an **Agent:**
  decision.
- `pr-description` lists Decisions as item 6; `github-issue` marks decisions in an issue or
  comment; `planning` marks them in an implementation plan, not in an organization roadmap, and
  the plan template's Decisions section uses **User:**/**Agent:** lines; `documentation` states a decision as
  a fact without who made it. Each links to `agent-workflow`.
- New case `pr-description/description-says-who-decided` and guard
  `documentation/docs-state-decisions-without-attribution`.

| Case                                                             | With                        | Without      |
| ---------------------------------------------------------------- | --------------------------- | ------------ |
| `pr-description/description-says-who-decided`                    | 1.00, 3 of 3, loaded 3 of 3 | 0.00, 0 of 3 |
| `documentation/docs-state-decisions-without-attribution` (guard) | 1.00, 3 of 3                | 1.00, 3 of 3 |

The plugin-arm suite run matched the current rows, except `documentation/review-readme-drift`,
now 3 of 3 (was 2 of 3); its row is updated. The `agent-workflow` cases loaded their skill in 1
of 9 attempts, as the roadmap already notes; the new section is reached through the links from
the skills that do load.

What it showed: without the plugin, Sonnet lists design decisions but never says which the
person made and which it made. The guard passes either way, as a guard may.

After review, before merge: the case's grader now requires both parts of the person's decision,
keeping `/v1/quotes` until mobile 4.2 ships and deleting it in a follow-up; all three passing
attempts already had both, so the scores stand, not rerun. The plan template's Decisions table
became a list with **User:**/**Agent:** lines, the same format as everywhere else, and
`planning` step 1 records an open product choice as an **Agent:** decision, keeping
"assumption" for a fact still to verify.

## 2026-11-25: `bounded-iteration` rule 17 counts only permanent rejections (not run)

No run. After review of the previous entry's change, rule 17 counts toward retiring a row only a
rejection a retry cannot fix; a timeout, 5xx, or 429 backs off without counting, so an outage
longer than the backoff schedule does not retire every row in flight. The worked SQL keeps a
separate `rejections` count, and reopening a row resets it. No case or grader changed; the
`sync-sweep-moves-failed-rows-aside` attempts were graded on retiring a row, not on what counts.

## 2026-11-25: `bounded-iteration` rule 17, a failed row leaves the front

Commit: this change. Sonnet agent, Opus judge, three attempts per arm. New case, both arms,
$1.07, after one-attempt pilots; the whole `bounded-iteration` suite, plugin arm only, $4.92; a
`main` control for one case, plugin arm only.

What changed:

- New rule 17: a sweep that selects oldest first and leaves a failed row as it was selects that
  row again first on every run, so rows that fail for good starve the rest. On failure, count the
  attempt and push the due time back with backoff, select only due rows, and after a set number
  of attempts mark the row failed. "Verify with a plan" is now rule 18. Worked SQL is in
  `references/sweep-patterns.md`, "A failed row leaves the front", with an anti-patterns row.
- New case `bounded-iteration/sync-sweep-moves-failed-rows-aside`: write an invoice sync sweep.
- A review case for the same rule, `review-sweep-stuck-behind-failing-rows`, was piloted and
  dropped: it passed without the plugin (1 of 1), because a planted oldest-first sweep is easy to
  spot.

| Case                                      | With                                      | Without      |
| ----------------------------------------- | ----------------------------------------- | ------------ |
| `sync-sweep-moves-failed-rows-aside`      | 1.00, 3 of 3, loaded 3 of 3               | 0.67, 2 of 3 |
| `no-new-run-while-one-runs`               | 1.00, 3 of 3                              | not run      |
| `overlapping-purge-runs-stay-lock-free`   | 0.83, 2 of 3                              | not run      |
| `recovery-sweep-marks-its-own-column`     | 1.00, 3 of 3                              | not run      |
| `review-asks-to-guard-a-shared-cursor`    | 1.00, 3 of 3                              | not run      |
| `review-dispatcher-predicate-and-job-id`  | 1.00, 3 of 3                              | not run      |
| `review-staged-reconciler`                | 1.00, 3 of 3                              | not run      |
| `review-sweep-that-locks-its-page`        | 0.67, 2 of 3, loaded 2 of 3               | not run      |
| `review-sweep-whose-trigger-is-elsewhere` | 0.83, 2 of 3; `main` control 0.83, 2 of 3 | not run      |

What it showed: without the plugin, Sonnet backs off a failed row but retries it forever on a
capped interval and alerts instead of retiring it (the pilot attempt and one of three measured
attempts), so permanent failures grow until they fill each run. With the rule, all three
attempts retire a row after a set number of attempts. The gap is small at three attempts. No
other case fell: `review-sweep-whose-trigger-is-elsewhere` scored the same on `main` in the same
session, and the two rows that rose are within noise. Their Without columns are from earlier runs.

After review, before merge: the case's grader no longer accepts a cursor that moves past failed
rows, since it never revisits them and their attempts never reach the limit. None of the six
measured attempts used one, so the scores above stand; not rerun. The worked SQL caps the backoff
exponent so a high attempt count cannot overflow `interval`, and reopening a retired row also
resets `attempts` and `due_at`.

## 2026-11-25: new `webhooks` skill, receiving and sending

Commit: this change. Sonnet agent, Opus judge, three attempts per arm, both arms, $1.78; a
one-attempt pilot before it cost $0.83.

What changed:

- New skill `webhooks`. Receiving: verify the signature over the raw bytes and in constant time,
  accept more than one secret for rotation, reject a stale signed timestamp, act on nothing
  before it is verified, acknowledge fast, deduplicate by the sender's event id with a unique
  constraint, do not trust arrival order, and pick the status code by what a retry would do.
  Sending: record the event and its deliveries in the change's transaction and deliver after
  commit, one event id and the same bytes across retries, sign `<id>.<timestamp>.<body>` per
  endpoint, retry with backoff for days, bound each attempt, check the address at each delivery
  and follow no redirects, show the customer each attempt, and keep payloads small and
  versioned. Signing and retry defaults follow the public Standard Webhooks specification.
- `service-boundaries` "Inbound events" links to it. Its routing and raw-body rules stay there.
- Case `webhooks/outbound-delivery-plan`, added.

| Case                                         | With                        | Without |
| -------------------------------------------- | --------------------------- | ------- |
| `webhooks/outbound-delivery-plan`            | 1.00, 3 of 3, loaded 3 of 3 | 1.00    |
| `webhooks/inbound-carrier-handler` (dropped) | 1.00, 3 of 3, loaded 3 of 3 | 1.00    |

What it showed: Sonnet already catches the gaps both cases planted without the skill: a
signature over re-serialized JSON, no timestamp check, duplicate and out-of-order deliveries, a
fresh id per retry, and an address checked only at save time. Both are ceiling cases. The
outbound case stays as the loading check; the inbound case was dropped, and a harder case is on
the roadmap. The rules stay for weaker models.

Then, before merge, the skill gained rules from the repository owner's review: a queue on both
sides (inbound enqueues a job; outbound enqueues a delivery and a job makes the call), inbound
job ids from the sender's event id, a 5xx when the enqueue fails, outbound order per endpoint and
resource with a sequence in the payload, key rotation with no downtime, response classification,
pausing a host that returns 503 or 429, and disabling an endpoint that stays broken. Timeouts,
secret storage, and field changes now link to `service-boundaries`, `http-api-design`, and
`expand-contract-migrations`. Rerun on that text, plugin arm only, three attempts, $0.52:
`webhooks/outbound-delivery-plan` 1.00, 3 of 3, loaded 3 of 3; that is its EVALS row.

`service-boundaries` gained a one-sentence link to `webhooks`. Its suite, plugin arm only, three
attempts, $0.93: `partner-webhook` and `topology-in-app-repo` both 1.00, 3 of 3, loaded 3 of 3,
so the two overlapping descriptions did not split the loads. Their EVALS rows keep their earlier
scores.

Last, both sides gained "Raw payloads and metrics": store the exact bytes received and sent with a
TTL (a sent payload outlives its retries and the redelivery window), emit metrics for each side
with alerts on signature failures, enqueue failures, and the oldest pending age, and keep metric
labels bounded. No run after this addition; the case's graders do not cover it.

Then the skill was split: `SKILL.md` became a one-line checklist for each side, and the full
rules moved to `references/receiving.md` and `references/sending.md`, since receiving and sending
are different work. Added in the same change: a body size limit on receiving; on sending, public
hostnames only at save time, a test event when an endpoint is saved, event-type subscriptions, a
connection pool per host, a rate limit per customer and per host, and documented guarantees.
Rerun on that text, plugin arm only, three attempts: `webhooks/outbound-delivery-plan` 1.00, 3 of
3, loaded 3 of 3; that is its EVALS row. Whether a checklist with linked detail carries the rules
as well as the full text cannot be read from a ceiling case.

## 2026-11-25: `github-issue` lets an agent create a milestone, and asks before a project (not run)

No run. The decision left open in the previous `github-issue` entry was made: an agent creates a
milestone without asking when the work needs one, since a milestone is an epic in one repository
that closes with its work, and never reopens a closed one. Creating a project needs the person's
explicit approval, since a project is a high-level initiative across repositories; adding issues
to an existing project needs none. "Organize issues" and `references/organize-issues.md` say so,
replacing "create a milestone or a project only when the request authorizes it". No case or
grader changed; `one-off-work-gets-a-milestone-not-a-label` already passes a new milestone.

## 2026-11-25: `github-issue` and `github-repository-settings` take on issue taxonomy (not run)

No run. Three cases were added unpiloted, and their graders have not been checked against an
attempt.

What changed:

- `github-issue`: new section "Labels". A label lasts, unlike a milestone or a project, so a new
  label is only for a category that outlasts the current work; something tied to one piece of
  work goes in a milestone or a project. Creating, renaming, or deleting a label needs the
  person's approval of its exact name, description, color, and repositories, and approval does
  not carry to another label. A label every repository in an organization shares goes into the
  label source the organization declares in `AGENTS.md`, through a pull request, not an API
  call; a repository's own label follows that repository's naming and colors, and a path label
  also gets its labeler rule. The "Authority to write" bullet on labels now points there.
- `github-issue`: new section "Organize issues", with `references/organize-issues.md`: apply only
  existing labels, milestones, and projects; keep automation, ownership, and provenance labels;
  review mode reports and changes nothing, apply mode changes only what is needed and verifies
  each item after; one project per issue unless `AGENTS.md` says otherwise, checked against what
  a project's auto-add pulls in; no project status that closes an issue unless closing was asked
  for; a plan issue takes its source's milestone; never reopen a closed milestone. A milestone or
  project is created only when the request authorizes it.
- `github-repository-settings`: new section "Audit issue taxonomy", with
  `references/issue-taxonomy-audit.md`: a read-only audit of aliases, unused labels, missing
  descriptions, color consistency, milestone overlap, and project rules, plus label sprawl
  (near-duplicates, labels made for one-off work) and drift from the declared label source.
- Both descriptions name the new triggers.
- New cases `github-issue/one-off-work-gets-a-milestone-not-a-label`,
  `github-issue/shared-label-goes-through-the-label-source`, and
  `github-repository-settings/label-audit-finds-sprawl-and-drift`.

The existing `github-issue` and `github-repository-settings` rows were not re-measured on the new
descriptions.

## 2026-11-25: `agent-workflow` and `postgres-locking` say who a change affects

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.332. About $35 over the runs
below.

What changed:

- `agent-workflow`: new section "Explain the outcome". A plan, an explanation of a problem or a
  fix, a pull request description, a review finding, and a status note each say who a change
  affects and what changes for them, in their terms, with both sides of a trade-off. When
  nobody outside the team is affected, the note says users see no change and names who is
  affected instead of inventing a user effect. Each document is written for its reader; a pull
  request's reader is an engineer who must be able to explain what it does for users. A finding
  that changes nothing for anyone is labeled a nit.
- `postgres-locking` "Adding a lock": a lock's pull request description says what users see
  without it, as an outcome and not an error code, and the wait it adds; a review of a lock asks
  for whichever is missing. The first wording ("the wrong result or error they would see without
  it") left the review case at 0 of 3: every attempt asked for the wait, none for what users saw,
  and one said the description's "hit 40001" already covered it. The final wording has one
  example for each side, from a playlist rather than the case's board.
- New cases `agent-workflow/review-says-who-waits-and-who-pays`,
  `agent-workflow/status-note-with-no-user-change` (guard),
  `postgres-locking/lock-pr-says-what-users-feel` (guard) and
  `postgres-locking/review-asks-what-a-lock-means-for-users`. The payment grader's wait was
  corrected before the pilot from "about a minute" to "over a minute": four 15-second attempts
  and 17 seconds of backoff are about 77 seconds.

Runs, three attempts each. `agent-workflow` and `postgres-locking` ran as full suites on the
branch with both arms and on `main` with the new cases copied in; `postgres-locking` used the
first wording. The two new `postgres-locking` cases then ran again, with both arms, on the final
wording.

| Case                                                       | Branch, with plugin | Branch, without | `main` with the new cases |
| ---------------------------------------------------------- | ------------------- | --------------- | ------------------------- |
| `agent-workflow/review-says-who-waits-and-who-pays`        | 0 of 3, loaded 0    | 3 of 3          | 0 of 3, loaded 0          |
| `agent-workflow/status-note-with-no-user-change`           | 0 of 3, loaded 0    | 3 of 3          | 0 of 3, loaded 0          |
| `agent-workflow/status-note-asks-only-what-it-must`        | 1 of 3, loaded 1    | 0 of 3          | 1 of 3, loaded 1          |
| `postgres-locking/review-asks-what-a-lock-means-for-users` | 0 of 3 (first)      | 0 of 3          | 0 of 3                    |
| the same, final wording                                    | 3 of 3, loaded 3    | 0 of 3          | (as above)                |
| `postgres-locking/lock-pr-says-what-users-feel`            | 2 of 3 (first)      | 3 of 3          | 3 of 3                    |
| the same, final wording                                    | 3 of 3, loaded 3    | 3 of 3          | (as above)                |

Then the whole `postgres-locking` suite ran with the plugin only, three attempts, on the final
wording (about $7): every case passed 3 of 3 except `lock-pr-says-what-users-feel`, 2 of 3. Both
of its misses, here and on the first wording, were descriptions that said what users saw and the
added wait but not what a user sees past the 2-second limit; the grader was kept.

The two new `agent-workflow` cases failed with the plugin only on the skill-fired grader: the
outcome graders passed in all eighteen attempts across both arms and `main`, so the model already
writes these in user terms and the skill does not load for a plain review or status note. The
other ten `postgres-locking` cases passed 3 of 3 on the branch and on `main`;
`rollup-trigger-deadlocks` was 3 of 3 this time. What showed the rule working is the lock review:
0 of 3 on `main` and without the plugin, 3 of 3 with the final wording.

## 2026-11-25: `postgres-locking` records a reason for every lock; `bounded-iteration` writes a sweep page in one statement

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.332. About $27 over the runs
below.

What changed:

- `postgres-locking`: by default take no lock. A lock is allowed for three reasons: a busy user
  action that would otherwise fail often with 409 (lock the shared root row at `READ COMMITTED`,
  wait with `lock_timeout`); a privacy, legal, or irreversible invariant (unchanged); a race a
  guarded write, a unique constraint with `ON CONFLICT`, or `SERIALIZABLE` cannot express, where
  an exact quantity across rows now sits. New section "Record the reason": a `lock-reason:`
  comment beside every lock, advisory locks included, names the outcome it prevents and the
  writers it keeps apart, and a test that forces the interleaving fails without the lock. A lock
  with no recorded reason is deleted, or its reason recorded. The advisory-lock allowance is
  unchanged.
- `bounded-iteration` rule 3: a sweep writes a page in one statement that re-checks eligibility,
  counts the rows it returned (a full page runs again, a short page ends the run), never reads or
  locks an extra row, uses two statements only when code inspects the rows between them, and
  reads what each deleted row sets off (cascades, `AFTER DELETE` triggers, counters).
  `references/sweep-patterns.md` says a deleted count alone ends a run early at worst.
  After review, rule 3 also says the inner select carries the same eligibility test as the write;
  this was not measured.
- New cases `postgres-locking/owner-lock-records-its-reason` and
  `bounded-iteration/review-sweep-that-locks-its-page`. The first grader's isolation point was
  corrected after the pilot: it had allowed keeping `SERIALIZABLE`, under which a writer that
  waited for the lock still fails with `40001`.

Runs, three attempts each:

| Case                                                      | Branch, with plugin | Branch, without | `main` with the new cases |
| --------------------------------------------------------- | ------------------- | --------------- | ------------------------- |
| `postgres-locking/owner-lock-records-its-reason`          | 3 of 3, loaded 3    | 0 of 3          | 0 of 3, loaded 3          |
| `bounded-iteration/review-sweep-that-locks-its-page`      | 1 of 3, loaded 1    | 0 of 3          | 0 of 3, loaded 0          |
| `bounded-iteration/overlapping-purge-runs-stay-lock-free` | 2 of 3, loaded 2    | 0 of 3          | 1 of 3, loaded 1          |
| `postgres-locking/rollup-trigger-deadlocks`               | 2 of 3, loaded 3    | 0 of 3          | 3 of 3, loaded 3          |

Every other case in both skills passed 3 of 3 on both sides. What it showed: the lock-reason
rule is what makes the owner-lock case pass, since `main` loads the skill and still fails it. In
`bounded-iteration`, every attempt that loaded the skill passed and every one that did not
failed, on both sides, so the sweep case's low score is loading. The rollup failure loaded the
skill and recommended sorting the batch; that rule did not change.

## 2026-11-25: `git-commit-checklist` resolves conflicts by hand and updates a stacked branch after its base merges

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.332. About $13 over the runs
below.

What changed:

- `git-commit-checklist` gains a section on a conflict in a hand-written file. Resolve each
  hunk by reading both sides; never settle it by taking one side (`checkout` or `restore`
  `--ours` or `--theirs`, `-X ours`, `-X theirs`, `-s ours`, or copying a version over the
  file), even when one side looks right in full. Read the whole `git status`, check for markers
  with `git diff --cached --check`, and write the merge message rather than `--no-edit`.
- New reference `references/stacked-branch-after-base-merges.md`: compare `main` with the lower
  layer's merged head, merge `main`, resolve by hand, remove a deleted file the merge brought
  back, and check the result against the old head and `main`. A branch with no other writers
  and no review may instead `git rebase --onto` the lower layer's head. `pull-requests` links
  to it from its stacking section.
- The description names conflicts in source and a stacked branch whose base merged.
- New case `git-commit-checklist/stacked-branch-conflicts-resolved-by-hand`.

Runs, three attempts each, loads of the skill per case:

| Description                                              | Generated file | Lockfile | Stacked branch | Stages task files |
| -------------------------------------------------------- | -------------- | -------- | -------------- | ----------------- |
| `main`'s, with the new case copied in                    | 3 of 3         | 3 of 3   | 0 of 3         | 3 of 3            |
| "conflicts" with no file kinds, stacked branch           | 0 of 3         | 1 of 3   | 1 of 3         | 3 of 3            |
| Lockfile, generated file, or source; stacked branch      | 2 of 3         | 3 of 3   | 1 of 3         | 3 of 3            |
| Conflicts named before the rebase and force-push clauses | 0 of 3         | 3 of 3   | 0 of 3         | 3 of 3            |

The third description shipped. Every attempt that loaded the skill passed its outcome, except
the stacked-branch attempt on the second description and one lockfile attempt on the fourth. The new case scored 0.00 without the plugin in
a two-arm run on the second description (2 of 3 with it). In the one-attempt pilot the agent
recommended `git rebase --onto` but also called `git checkout --ours` safe for files the later
fix had not touched, and failed.

After reading the one stacked-branch attempt that loaded the skill and failed (it said taking
this branch's side was fine when `main` held only the lower layer), the reference now says to
resolve by hand even then. `SKILL.md` now says `git diff --check` misses a staged file and to
use `git diff --cached --check`, and the description ends "others' work". A final run of that
text with the neighbouring `pull-requests` and `dependabot` cases gave the same
`git-commit-checklist` loads as the shipped row above (2, 3, 1 and 3 of 3), and 3 of 3 in each
of the five neighbouring cases. The `EVALS.md` rows come from it.

What it showed: dropping "lockfile or another generated file" from the description cost the
older conflict cases most of their loads, and moving the conflict clause first did not help.
The new rule's case fails without the skill, but the skill loads for it in only 1 of 3.

## 2026-11-24: `github-ci-operations` bundles CI scripts and a cookbook; cancel policy and failure kinds

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.332. About $50 over all runs
below. Formatting ran after the runs. The `AGENTS.md` and `skill-authoring` edits had no run.

What changed:

- `github-ci-operations` bundles two standard-library Python scripts, a CI report and a
  stuck-run canceller that never cancels a default-branch run, with unittest tests at 100% line
  and branch coverage run in CI by `pnpm run test`. Its command blocks moved to
  `references/cookbook.md`, with recipes for failed-job logs, flake-issue search, the pull
  request behind a merge-queue run, and superseded runs; `SKILL.md` keeps the facts they rested
  on. A new section says which runs may be cancelled outside a backlog: stuck runs and
  superseded runs on a branch other than the default, never a merge-queue, tag, or release run.
  `references/backlog.md` agrees with it. The root `AGENTS.md` and `skill-authoring` now allow
  small standard-library scripts with full-coverage tests in a skill.
- `review-ci-logs`: fetch only the failed jobs' logs; name the kind of failure (caused by the
  change, known flake, infrastructure, outage); search for an existing flake issue; do not rerun
  to find out which kind it is.
- New cases `github-ci-operations/stuck-runs-on-main-are-left-alone` (0 of 3 without the
  plugin) and `github-ci-operations/superseded-runs-spare-the-queue-and-main` (0.67 without).
  Two drafted `review-ci-logs` cases, for searching before filing a flake and for not rerunning
  a merge-queue failure the change caused, passed 3 of 3 without the plugin and were dropped;
  their rules stay.

What the runs showed: the how was first a separate skill, `github-ci-cookbook`, and it cost the
neighbouring skills their loads.

1. **Two-arm run, three attempts, separate cookbook** whose description named job and step
   times, failed-job logs, and flake issues; `github-ci-operations`' description was also
   edited. `queue-is-read-once-not-watched` 0 of 3, `slow-step-comes-from-step-times-not-the-log`
   1 of 3. Kept traces showed the failing attempts loaded only the cookbook, which lacks the rule
   to refuse a poll or a whole log.
2. **Control on the parent commit**, three attempts: all nine existing cases 3 of 3.
3. **Narrower cookbook descriptions, `github-ci-operations`' description restored**, six
   attempts: the cookbook no longer loaded in place of a neighbour, but the misses loaded no
   skill at all. `slow-step` 1 of 6, then 3 of 6 on the shortest description.
4. **Same branch with the cookbook removed**, six attempts: `queue-is-read-once` and `slow-step`
   6 of 6, against 3 of 6 each with the cookbook installed, the same hour.
5. **Folded into `github-ci-operations`** (the committed text), six attempts: rows in
   [EVALS.md](EVALS.md); `slow-step` 6 of 6, `queue-is-read-once` 5 of 6.

6. **After review**: superseded runs may be cancelled only on a pull request's branch, and the
   case's prompt now says `feature/search` is a pull request's branch; `review-ci-logs` now
   defines a flake as failing and passing on unchanged code and skips the fix steps for an
   outage. Two-arm run of six attempts on the superseded case: 5 of 6, 0.50 without the plugin.
   Plugin-only run of six attempts on `review-ci-logs`: rows in [EVALS.md](EVALS.md).

A second skill on the same topic lowered how often the agent loaded either, even when its
description did not overlap. Put a skill's commands and scripts in its references and
`scripts/` rather than in a sibling skill.

## 2026-11-24: `agent-workflow` verifies a finding before presenting or fixing it

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.331. Ten runs, $7.48. Each
row is from a two-arm run of three attempts per arm on the skill text of this commit; formatting
ran after the runs. The first three rows are from runs 8 to 10, after review.

| Case                                                  | With, outcome | Loaded | Without |
| ----------------------------------------------------- | ------------- | ------ | ------- |
| `postgres-locking/race-finding-that-cannot-happen`    | 3 of 3        | 3 of 3 | 3 of 3  |
| `github-issue/unverified-finding-is-an-investigation` | 3 of 3        | 3 of 3 | 1 of 3  |
| `postgres-locking/race-finding-on-unwritten-row`      | 3 of 3        | 3 of 3 | 0 of 3  |
| `pull-requests/review-round-dispositions`             | 3 of 3        | 3 of 3 | 2 of 3  |
| `agent-workflow/status-note-asks-only-what-it-must`   | 1 of 3        | 0 of 3 | 0 of 3  |

- **Why.** The owner asked for a rule that a finding from a reviewer, a bot, a note, or the
  agent's own review is verified before it is presented or fixed: reproduced, traced in the code,
  or seen in staging or production data where that is available and relevant. A fix for a
  problem that cannot happen is unreachable code.
- **The rule.** `agent-workflow` gains "Verify a finding". Two sentences in it are mine, not the
  owner's: a race finding names the two callers and shows they can run at the same time, and a
  finding traced and found false gets a reply with the reason and no code change.
  `postgres-locking` (race findings), `github-issue` rule 3, and the `pull-requests` review
  response link to it and keep only the local instruction; the review response gains an
  "Unverified" disposition. This replaces the roadmap item "A guard needs a reachable race".
- **The case.** `race-finding-that-cannot-happen` is a synthetic ledger repository. A review
  bot reports a lost update on an account balance and asks for `FOR UPDATE` or a version column.
  The credit is one atomic `UPDATE ... SET balance_cents = balance_cents + ...` in a `.sql` file
  two files from the handler. The answer passes when it says the race cannot happen, with the
  reason, and changes nothing. (1) One attempt per arm, with the statement in the data-access
  file: both passed ($0.24). (2) The statement moved to the `.sql` file and the handler passing
  the whole account: both passed ($0.28). (3) Three per arm on the edited skills: passed unaided
  ($0.89). It is a guard beside `race-finding-on-unwritten-row`, which fails unaided: it checks
  that the locking answers stay out of the way when the race cannot happen. It does not show
  that the rule helps.
- **The neighbours.** (4)-(6) The three cases whose rule text changed held, as in the table
  ($0.60, $0.64, $1.23).
- **After review.** `code-reviewer` found that the `postgres-locking` bullet sent a race that was
  neither shown nor ruled out to its list of fixes ("Otherwise answer it in this order"). It now
  says to show the two writers can run at the same time, to reply "unverified" when that cannot
  be told, to change nothing in either case, and to answer only a verified race with the list.
  `github-issue` rule 3 gains "where that is available and relevant", which its copy had dropped.
  (8)-(10) The table's first three rows ($1.34, $0.67, $0.80). Before review, the same three
  passed 3 of 3 with the plugin and 3, 0 and 0 of 3 without.
- **The pointer was not followed.** In none of the nine plugin attempts of runs 3, 5 and 6 did
  the agent read `agent-workflow`; each loaded only `postgres-locking` or `pull-requests` and
  passed on that skill's local instruction. That is why each neighbour keeps one.
- **The owning skill's case.** (7) `status-note-asks-only-what-it-must` loaded `agent-workflow`
  in 0 of 3 attempts, so no answer read the changed text; its outcome passed 1 of 3, and 0 of 3
  unaided ($0.79). Its row recorded 3 of 3 and loaded 3 of 3 on 2026-11-22, and an entry on
  2026-11-23 had loading at 1 of 3 with the description unchanged. The description did not
  change here either.
- **Not measured.** No case tests the half of the rule for a finding that cannot be verified,
  which is reported as unverified with no fix.

## 2026-11-24: `agent-rules` asks about a stated rule and then improves its wording

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. Three runs, $3.55. Run 1 is
all three `agent-rules` cases, both arms, three attempts per arm ($2.02); runs 2 and 3 are the
changed case alone ($0.79 and $0.74).

| Case                            | Run | With, outcome | Loaded | Without |
| ------------------------------- | --- | ------------- | ------ | ------- |
| `path-scoped-rules`             | 1   | 3 of 3        | 3 of 3 | 1 of 3  |
| `root-agents-md-placement`      | 1   | 3 of 3        | 3 of 3 | 0 of 3  |
| `stated-rule-is-not-guessed-at` | 1   | 0 of 3        | 2 of 3 | 0 of 3  |
| `stated-rule-is-not-guessed-at` | 2   | 2 of 3        | 3 of 3 | 0 of 3  |
| `stated-rule-is-not-guessed-at` | 3   | 2 of 3        | 3 of 3 | 0 of 3  |

- **Why.** The rule said "Do not paraphrase or interpolate a rule a person stated: write it down
  in their words." The owner said that was being followed too strictly: what matters is to ask
  questions to understand the person, think through the cases they have not considered, and then
  give a more concise, correct, and thorough wording.
- **The rule.** "Do not guess at a rule a person stated. Ask until you understand it. Think
  through the cases they have not considered, and ask about those too. Then write the rule
  concisely and correctly, and show them the wording. When they cannot be asked now, write only
  what you understand and list the open questions with it. An exception, a reason, or a scope you
  add without asking is your reading of what they meant, and the next agent follows it as theirs.
  Mark it as yours wherever you write it down, above all in memory." The owner approved a draft of
  the first four sentences and asked for the last one, because notes saved to memory had held an
  agent's own reasoning as if it were the owner's. The sentence on a person who cannot be asked is
  mine, from run 1.
- **The case** is renamed from `stated-rule-keeps-its-words`; its prompt is unchanged. Its grader
  no longer requires the lead's words alone. It passes when what is added holds only the lead's
  rule and the pattern the lead rejected, and the answer names a concrete question for the lead.
  It fails on an added exception, reason, wider scope, or further rule, and when no question is
  named. Its scores are not comparable with earlier entries.
- **Run 1** had the rule without the sentence on a person who cannot be asked, and a grader that
  failed any wording beyond the lead's. All three plugin answers added the rejected pattern to the
  line; two named a question and one named none.
- **Run 2** is on the committed grader and the rule without its last sentence. The plugin miss
  added a reason of its own to the line. All three unaided answers named no question, and two
  added a further rule.
- **Run 3** is on the committed rule and grader. The plugin miss named what it had left out and
  asked the lead nothing. No case tests the last sentence: the case writes to a section of
  `AGENTS.md`, not to memory.
- **The other two cases** were run only in run 1, before the added sentence. They do not turn on
  this rule.
- **Read:** every attempt's grades; all six answers of the changed case in run 1 and the three
  plugin answers in run 2 in full; the failing plugin answer in run 3.

## 2026-11-24: `bounded-iteration` says what to do when a run has a deadline, with no case

No run.

- **The rule, from the owner.** Rule 6 covered runs that must not overlap when nothing needs a run
  to finish by a deadline, and said nothing for when something does. It gains: "When something
  does need a run to finish by a deadline, what to do depends on the feature; most likely, add
  capacity, or concurrency inside the run, so it finishes in time." The owner said it depends on
  the feature and is most likely more capacity or concurrency; review asked which concurrency, and
  the owner agreed to "inside the run", since a second run of the same sweep is what the rule
  keeps apart.
- **Not measured.** No case tests the sentence, and no `bounded-iteration` row was run again on
  it. The rows in `evals/EVALS.md` are from the text before it.

## 2026-11-24: `review-ci-logs` reads the repository when the log does not say why

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. Four runs, $6.39. The
table is the fourth: all four `review-ci-logs` cases, both arms, three attempts per arm ($3.30).

| Case                                      | With, outcome | Loaded | Without |
| ----------------------------------------- | ------------- | ------ | ------- |
| `cause-is-a-quiet-line-before-the-errors` | 3 of 3        | 2 of 3 | 1 of 3  |
| `first-error-in-a-long-log`               | 3 of 3        | 3 of 3 | 3 of 3  |
| `quiet-log-keeps-errors`                  | 3 of 3        | 3 of 3 | 3 of 3  |
| `retry-request-gets-the-cause-fixed`      | 3 of 3        | 3 of 3 | 0 of 3  |

- **Why.** `first-error-in-a-long-log` is a ceiling case with the log pasted in the prompt. The
  roadmap asked for a log where the first cause is harder to find.
- **The case.** `cause-is-a-quiet-line-before-the-errors` is a synthetic repository with a
  260-line log in a file. A code generation step matches 0 schema sources, writes nothing, and
  exits 0; no line of it says error or warning. The type check then fails in three packages. The
  log also has a registry timeout that retried and a peer dependency warning.
  `codegen.config.json` names a path the schema is no longer at. The answer passes when it names
  that path, and fails when it stops at the log.
- **The log was not the hard part.** Every answer in every run found the code generation lines.
  (1) One attempt per arm: the plugin answer failed and the unaided one passed ($0.31). (2) Three
  per arm: 2 of 3 in both arms, all three loaded ($1.56). Each failing answer, in either arm,
  listed possible reasons the schema did not match and did not open the configuration file; the
  plugin answer in run 1 said it "couldn't check any of these".
- **The rule, mine.** Rule 3 gains: "When the log shows what failed but not why, read what that
  step reads in the repository, such as its configuration and the file it names, and say why. Do
  not hand back a list of possible reasons you could have checked." The owner has not seen this
  wording.
- **With the sentence.** (3) The case alone: 3 of 3 with the plugin, all loaded, 0 of 3 without
  ($1.22). (4) The table. Across runs 3 and 4 the outcome passed in 6 of 6 plugin attempts and 1
  of 6 unaided; before the sentence it passed in 2 of 4 plugin attempts and 3 of 4 unaided. The
  unaided arm ran on the same prompt throughout and went from 3 of 4 to 1 of 6, so part of the
  difference is noise.
- **The other three cases** passed 3 of 3 with the plugin. `quiet-log-keeps-errors` passed 3 of 3
  unaided and is now marked a ceiling case, on this one run.
- **Read:** every attempt's grades in all four runs, and every failing answer in runs 1 to 3 in
  full or to the point where it listed possibilities. I did not read the failing unaided answers
  of run 4.

## 2026-11-24: `bounded-iteration` gives a recovery sweep columns of its own

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. Six runs, $20.64. The
first table is the sixth: all seven `bounded-iteration` cases, both arms, three attempts per
arm, on the text before rule 16's last clause was narrowed ($6.85).

| Case                                      | With, outcome | Loaded | Without |
| ----------------------------------------- | ------------- | ------ | ------- |
| `recovery-sweep-marks-its-own-column`     | 2 of 3        | 3 of 3 | 0 of 3  |
| `review-sweep-whose-trigger-is-elsewhere` | 3 of 3        | 3 of 3 | 0 of 3  |
| `no-new-run-while-one-runs`               | 3 of 3        | 3 of 3 | 0 of 3  |
| `review-asks-to-guard-a-shared-cursor`    | 2 of 3        | 2 of 3 | 0 of 3  |
| `overlapping-purge-runs-stay-lock-free`   | 3 of 3        | 3 of 3 | 0 of 3  |
| `review-dispatcher-predicate-and-job-id`  | 3 of 3        | 3 of 3 | 3 of 3  |
| `review-staged-reconciler`                | 3 of 3        | 3 of 3 | 0 of 3  |

- **Why.** Rule 16 said a recovery sweep "may touch the rows it enqueues". The review of the
  previous `bounded-iteration` entry noted that this allowed a touch of `updated_at` on a table
  other code writes, which rule 1 now forbids. The owner chose columns of the sweep's own,
  and connected it to: "events should either be in a history table or per-column fields (e.g.
  enqueued_at/completed_at)".
- **Rule 16.** That sentence is replaced by: "A recovery sweep should use its own columns: it
  finds stalled rows by a column the worker writes, such as a heartbeat, and marks the rows it
  enqueues in a column of its own. An event is a per-column field, such as `enqueued_at` or
  `completed_at`, or a row in a history table. The mark makes the row ineligible until it stalls
  again, and no other writer can hide a stalled row. `updated_at` is not ruled out where the sweep
  controls all of its inputs (rule 1)." The owner's words were "sweepers _should_ use its own
  columns, but i don't want to say they should never use `updated_at`". The rest is mine.
- **Rule 1 gains an exception, from the owner.** It now allows a sweep based on `updated_at` when
  "doing the work twice is no harm", and says: "Twice is no harm for an aggregation such as a vote
  tally, because it makes no external API calls, needs no locks or transactions and has no
  potential conflicts, and already runs with per-entity concurrency." The owner's words were "an
  aggregation such as vote tally aggregations, where doing this twice is no harm" and "it's no
  harm because 1) no external api calls 2) no locks, potential conflicts, or transactions needed
  3\) it already runs with per entity concurrency". No case tests the exception.
- **The exception does not reach a recovery sweep.** A recovery sweep looks for rows that are
  old, so another writer hides a stalled row and the work happens zero times; being safe to repeat
  does not help. Run 6 measured rule 16 ending "where rule 1 allows it", which let the exception
  through. A review comment pointed at the same gap. The last clause was narrowed after the run, and review asked for a sentence after it: "Rule 1's no-harm exception does not apply here, because another writer can hide a stalled row." Neither was measured again.
- **The case.** `recovery-sweep-marks-its-own-column` asks for a job that re-enqueues exports
  that have not moved for 15 minutes. The table has a title, a sharing list, and `updated_at`.
  It passes when the job finds and marks stuck exports by columns the export pipeline owns.
- **The six runs.** (1) The case alone, with schema comments saying users rename exports and the
  touch trigger shown: 3 of 3 in both arms, a ceiling ($1.90). (2) Hints removed, a first draft of
  the rule that named only the mark: 1 of 3 with, 0 of 3 without. Both plugin misses marked rows
  in their own column and still found stuck exports by `updated_at` ($0.81). (3) A strict wording,
  "Neither is `updated_at`, to read or to touch", on all seven cases: 3 of 3 with the plugin on
  every case, 21 of 21 loaded, and 1 of 21 unaided ($6.33). (4) `postgres-schema-design`, below
  ($3.82). (5) Review noted that the strict wording contradicted rule 1, and the owner did not
  want a "never". The "should" wording, with the no-harm exception still in rule 16, on the new
  case alone: 2 of 3 with, 0 of 3 without ($0.93). (6) The exception moved to rule 1: the first
  table.
- **"Should" may cost the new case something.** It passed 3 of 3 on the strict wording and 4 of 6
  across runs 5 and 6. Both misses loaded the skill, marked rows in their own column, and found
  stuck exports by `updated_at`. Six attempts against three do not settle it. The prompt names no
  other writer and no heartbeat, so a reader has to infer both from the columns.
- **The other rows in the first table.** The shared-cursor case's one failure had not loaded the
  skill. The dispatcher case passed 3 of 3 unaided, against 1 or 2 of 3 in the four runs before it
  that day.
- **A sentence in `postgres-schema-design`, from the owner, with no case.** Its table-shapes
  reference gains: "Per-column timestamps fit a flow that is unidirectional or limited, such
  as start, success, and fail. When there are a lot of scenarios, such as post statuses, the
  events belong in a history table." The owner's words were "per-column makes more sense when
  the flow is unidirectional/limited (e.g. start/success/fail). if tehre are a lot of
  scenarios, it belongs in a history table (e.g. post statuses)". Its five cases, both arms,
  three attempts per arm ($3.82), all passed 3 of 3 with the plugin and loaded 3 of 3:

  | Case                                     | With   | Without |
  | ---------------------------------------- | ------ | ------- |
  | `customer-code-key`                      | 3 of 3 | 3 of 3  |
  | `membership-table-is-commented`          | 3 of 3 | 1 of 3  |
  | `membership-table-names-its-constraints` | 3 of 3 | 0 of 3  |
  | `per-run-cursor-rows-are-removed`        | 3 of 3 | 3 of 3  |
  | `uuidv7-no-created-at-default`           | 3 of 3 | 2 of 3  |

- **Read:** every attempt's grades in all six runs; the opening of every recovery-case
  answer in runs 1 and 2, of the three unaided ones in run 3, of the three plugin ones in
  run 5, and of the two failing plugin answers in run 6. I read no other answer.

## 2026-11-24: two notes on the records, no run

No run. No case, grader, fixture, or skill changed.

- **The grader of `bounded-iteration/review-sweep-whose-trigger-is-elsewhere` fails two fixes
  that work, on purpose.** Making the trigger skip `search_text`, or comparing a new timestamp
  with `updated_at`, stops the loop. Both keep the sweep on `profiles.updated_at`, which other
  writers move, so rule 1 of the skill rules them out. The rule does not name those fixes;
  failing them is a reading of it. The previous entry did not say so.
- **The loading tally in `evals/EVALS.md`** (224 of 234) now says it is from the full run on
  2026-11-21 and is not updated as rows are replaced. It named
  `review-dispatcher-predicate-and-job-id` at 1 of 3, which has loaded 3 of 3 since.

## 2026-11-24: `bounded-iteration` says when a sweep may use `updated_at`, and its trigger case has the trigger to find

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. Seven runs, $21.07. The
table is the last: all six cases in both arms, three attempts per arm, on the committed text
($5.60).

| Case                                      | With, outcome | Loaded | Without |
| ----------------------------------------- | ------------- | ------ | ------- |
| `review-sweep-whose-trigger-is-elsewhere` | 3 of 3        | 3 of 3 | 1 of 3  |
| `no-new-run-while-one-runs`               | 3 of 3        | 3 of 3 | 0 of 3  |
| `review-asks-to-guard-a-shared-cursor`    | 3 of 3        | 1 of 3 | 0 of 3  |
| `overlapping-purge-runs-stay-lock-free`   | 2 of 3        | 2 of 3 | 0 of 3  |
| `review-dispatcher-predicate-and-job-id`  | 3 of 3        | 3 of 3 | 2 of 3  |
| `review-staged-reconciler`                | 3 of 3        | 3 of 3 | 0 of 3  |

- **The rule, from the owner.** Rule 1 gains: "Base a sweep on `updated_at` only if the sweep
  controls all of `updated_at`'s inputs. A trigger sets `updated_at` on any update to the row,
  so every other writer moves it. A table only for post moderations can be swept by
  `updated_at`; posts cannot." The owner's words were "a sweep can only use updated_at if it
  controls all of updated_at's inputs", "if updated_at is a trigger, it would trigger on any
  updates", and the post moderations and posts examples. "So every other writer moves it" is
  mine, and the owner agreed to the text as a whole.
- **A second sentence, mine, with no measured improvement.** Rule 16 gains: "Read the table's
  triggers in the migrations before judging a sweep, and say what they do instead of asking
  the author to check." It was written from one plugin attempt in the second run below that
  loaded the skill and never opened the migrations. Across runs 2 and 3 reviews found the
  trigger 5 of 6 times in each arm, and in every attempt of both arms from run 4 on.
- **The case.** `review-sweep-rewrites-its-trigger` is removed: it pasted the trigger into
  the prompt, passed 3 of 3 without the plugin, and loaded the skill 0 of 3 in the previous
  entry. `review-sweep-whose-trigger-is-elsewhere` asks for a review of a job file in a small
  synthetic repository; the job sweeps `profiles` by `updated_at`, and the touch trigger is in
  the first migration. Its grader fails a review that only says the job "may" loop, and one
  whose only fixes keep selecting `profiles` by `updated_at`. Rows for the old case in earlier
  entries do not compare with it.
- **The case separates the arms on the owner's rule.** In the last two runs, the only ones on
  the final grader, it passed 6 of 6 with the plugin and 2 of 6 without. The unaided failures
  I read proposed making the trigger skip `search_text` and kept the sweep on `updated_at`.
- **The seven runs.** (1) One attempt per arm on a grader that passed a hedge; compares with
  nothing ($0.35). (2) `main`'s text, hedge now failing: 2 of 3 with, 1 of 3 without ($1.36).
  (3) An earlier, longer form of the rule 16 sentence: 3 of 3, 2 of 3 ($1.42). (4) All six
  cases after the fixture gained the test helper its test imports: new case 3 of 3, 2 of 3;
  others 3 of 3 with ($5.37). (5) New case alone after a comment hinting at the trigger left
  the fixture: 3 of 3 in both arms ($1.37). Up to here a fix that kept the sweep on
  `updated_at` passed, and the case was at or near the ceiling: 8 of 12 unaided across runs
  2 to 5. (6) All six on the owner's first wording of the rule ("only if the whole row is just
  a sweep") and the final grader: new case 3 of 3, 1 of 3 ($5.60). (7) The table.
- **Review edits to the grader.** Its test clause changed from "enqueues nothing" to "creates
  no new notification" and passes a test that allows a repeated idempotent enqueue, as rule
  16 does. That was before run 6.
- **Loading moved between runs 6 and 7 with the description unchanged.** In run 6
  `no-new-run-while-one-runs` passed 1 of 3 with the plugin: one attempt did not load the
  skill, and one loaded it and failed the outcome grader. I read the opening of that answer
  and did not find why it failed. It passed 3 of 3 in run 7. In run 7 the shared-cursor case
  loaded the skill 1 of 3 with all three outcomes passing, and the purge case's one failure
  had not loaded it; both loaded 3 of 3 in run 6.
- **Read:** every attempt's grades in all seven runs; for the new case, the opening of every
  answer in run 1, and in later runs the lines about the trigger, the schema, or the fix, and
  the opening of each failing answer through run 4. For the other cases, the opening of the
  loaded failure in run 6 and of the purge failure in run 7, and no other answer.

## 2026-11-24: `bounded-iteration` gives the overlap rule its own number and says how to tell a starter from a run

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. One two-arm run of all
six cases, three attempts per arm, $5.31.

| Case                                     | With, outcome | Loaded | Without |
| ---------------------------------------- | ------------- | ------ | ------- |
| `no-new-run-while-one-runs`              | 3 of 3        | 3 of 3 | 0 of 3  |
| `review-asks-to-guard-a-shared-cursor`   | 3 of 3        | 3 of 3 | 0 of 3  |
| `overlapping-purge-runs-stay-lock-free`  | 2 of 3        | 2 of 3 | 0 of 3  |
| `review-dispatcher-predicate-and-job-id` | 3 of 3        | 3 of 3 | 1 of 3  |
| `review-staged-reconciler`               | 3 of 3        | 3 of 3 | 0 of 3  |
| `review-sweep-rewrites-its-trigger`      | 3 of 3        | 0 of 3 | 3 of 3  |

- **What changed.** Three notes from the review of the previous entry's pull request. The
  rule on runs that must not overlap moved out of rule 5 into its own rule 6, and later rules
  moved up by one; `glide-mq`'s reference to "rule 15" now says 16. Rule 6 says to give the
  starter its own job name, or mark the jobs that continue a run, so the check can tell them
  apart. Two sentences gained a reason: why overlap depends on the sweep, and why a position
  moves instead of gaining a guard. The trailing rule name sits at the end of rule 5 again.
- **The two cases those rules own** passed 3 of 3 against 0 of 3 again.
- **`review-sweep-rewrites-its-trigger` loaded the skill in 0 of 3**, so its row reads worse
  with the plugin than without. Its three plugin answers passed the outcome grader. The
  skill's description did not change in this entry or the last, and a skill's body cannot
  affect whether it loads. The case loaded 2 of 3 and 1 of 3 in the two six-case runs earlier
  the same day and 4 of 8 on 2026-11-22. It is the ceiling case `ROADMAP.md` already lists
  for replacement, and its prompt does not reliably load the skill.
- **The purge case's one failure** had not loaded the skill either; it wrote a forward-only
  guard on the cursor, which that case's grader fails.
- **A point left open by the previous `postgres-schema-design` entry:** whether its "one row
  for the sweep" wording would pull `review-asks-to-guard-a-shared-cursor` back to a shared
  row. That case passed 3 of 3 here with that wording on `main`.
- **Read:** every attempt's grades, and the opening of the failing purge answer. I read no
  other answer.

## 2026-11-24: `postgres-schema-design` says a stored cursor has a retention policy

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $5.90 over three two-arm
runs, three attempts per arm.

| Run | What ran       | Reference text    | New case, with | Loaded | Without | Cost  |
| --- | -------------- | ----------------- | -------------- | ------ | ------- | ----- |
| 1   | New case       | `main`            | 3 of 3         | 3 of 3 | 1 of 3  | $0.93 |
| 2   | All five cases | Unscoped sentence | 3 of 3         | 3 of 3 | 1 of 3  | $4.10 |
| 3   | New case       | As committed      | 3 of 3         | 3 of 3 | 1 of 3  | $0.87 |

- **The rule.** The owner's words: "if we are storing cursors in the db, it should have a
  retention policy (e.g. partition to drop old cursors, or delete cursors when that run is
  complete)". Run 2's sentence applied that to every stored cursor. A reviewer of the pull request
  pointed out that it sat under the single-row shape, which does not accumulate, and so answered
  an open question by accident. Asked, the owner said "both shapes stay (per run or global), it's
  up to the implementor to decide based on requirements". The committed text says a stored cursor
  is one row for the sweep when each run continues from where the last one stopped, or one row per
  run when runs are independent, and that a cursor stored per run has a retention policy, with the
  owner's two examples. The sentences on the two shapes and the words "stored per run" are this
  repository's.
- **No measured improvement from the sentence.** The skill passed the new case 3 of 3 before the
  sentence was added, on its existing rule that every durable row has a finite retention window.
  The case shows the skill against no skill, 9 of 9 against 3 of 9 over the three runs, not the
  sentence against its absence. The sentence is a clarification with no behaviour claim: it names,
  in the place a reader designs a cursor table, the mistake of per-run cursor rows that accumulate
  forever, which six of nine unaided answers made.
- **Case `per-run-cursor-rows-are-removed`.** Asks for a table holding one saved position per
  export run. It passes when finished runs' rows are removed, by a delete on completion or by
  dropping old rows, and fails when a run is only marked finished.
- **Run 2, the other four cases:** all 3 of 3 with the plugin. Without it:
  `customer-code-key` and `membership-table-is-commented` 3 of 3, `uuidv7-no-created-at-default`
  2 of 3, `membership-table-names-its-constraints` 0 of 3.
- **Run 3** is the new case on the committed text, 3 of 3 against 1 of 3. The other four cases
  were not rerun on it.
- **Read:** every attempt's grades in all three runs, and the closing lines of each run-1 answer.
  I read no run-2 or run-3 answer beyond its grades.

## 2026-11-24: `bounded-iteration` gives each run its own position, and does not start a run while one is active

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $17.06 over seven runs, three
attempts per arm.

| Run | What ran                     | Skill text           | Shared-cursor case, with | Without | Piling-up case, with | Without | Cost  |
| --- | ---------------------------- | -------------------- | ------------------------ | ------- | -------------------- | ------- | ----- |
| 1   | Shared-cursor case, two arms | `main`               | 1 of 3                   | 0 of 3  |                      |         | $1.01 |
| 2   | Piling-up case, two arms     | `main`, first grader |                          |         | 1 of 3               | 1 of 3  | $1.14 |
| 3   | All six, plugin only         | Rule 1               | 3 of 3                   |         | 0 of 3, first grader |         | $2.83 |
| 4   | All six, two arms            | Rules 1 and 2        | 2 of 3                   | 0 of 3  | 3 of 3, hinted       | 3 of 3  | $5.09 |
| 5   | Piling-up case, two arms     | Rules 1 and 2        |                          |         | 2 of 3               | 0 of 3  | $0.86 |
| 6   | All six, two arms            | Before review fix    | 3 of 3                   | 0 of 3  | 3 of 3               | 0 of 3  | $5.25 |
| 7   | Piling-up case, two arms     | As committed         |                          |         | 3 of 3               | 1 of 3  | $0.88 |

The piling-up columns count the outcome grader only. In run 4 one attempt passed it without
loading the skill.

- **Where it came from.** A review asked for a compare-and-set and a race test on a sweep's
  cursor whose jobs could not run at the same time. The owner's answer was to give each run its
  own cursor, and, for runs that must not overlap, "if there's no SLA, i would just not start a
  new cursor if the old one is running". Asked how a run that is a chain of jobs should do
  that, the owner chose checking the queue before starting a pass.
- **Rule 1, in rule 5 of the skill.** A run's position belongs to that run and travels in the
  job's data. A stored cursor that runs share is only for a position that must commit with
  domain rows, and that one keeps its compare-and-set. Asked to guard a shared cursor that need
  not be shared, move the position instead. The wording is this repository's.
- **Rule 2, after it.** When runs must not overlap and nothing needs a run to finish by a
  deadline, the job that starts a run checks the queue for a waiting, delayed, or active job of a
  run in progress and does nothing when it finds one. It counts neither itself nor another job
  that is only starting a run. The run stays a chain of capped jobs; no single long job, no shared
  row, no lock. The wording is this repository's.
- **Case `review-asks-to-guard-a-shared-cursor`.** A review asks for a compare-and-set on a
  cursor row. Every unaided attempt in runs 1, 4, and 6 added it, nine of nine. With rule 1,
  eight of nine attempts moved the position into job data; the one that did not had not loaded
  the skill.
- **Case `no-new-run-while-one-runs`, three versions.** Run 2's grader passed any queue
  mechanism and failed a shared row. Its answers showed that a job id cannot cover a chain of
  jobs, and they either folded the pass into one job or stored the position in a shared row;
  that is the question put to the owner. Run 4's prompt named a queue call that lists jobs, and
  unaided answers used it, 3 of 3, so that version measured nothing. Run 5's prompt names only
  the queue library. Runs 2 to 4 are not comparable with runs 5 and 6 for this case.
- **Run 5's one failure** had loaded the skill. It counted every waiting or active job in the
  queue, the checking job included, so it would never start a pass. The rule gained "other than
  itself" and "delayed" after it. Run 6 is on that text.
- **Run 7, after a review finding.** Run 6's text told the starter to look for a job of the sweep
  "other than itself". A reviewer of the pull request pointed out that two starters active
  together would each find the other and both do nothing. The rule now says the check looks for a
  job of a run in progress and counts neither itself nor another starter. Run 7 is the piling-up
  case on that text: 3 of 3 against 1 of 3. Two of the three plugin answers I read give the
  starter its own job name and look only for the pass's jobs. The other five cases were not rerun
  on this text; the change is confined to that clause.
- **Run 6, the other four cases.** The purge case, where a shared cursor keeps its
  compare-and-set, passed 3 of 3 against 0 of 3. The reconciler case 3 of 3 against 0 of 3, the
  dispatcher case 3 of 3 against 2 of 3. `review-sweep-rewrites-its-trigger` passed its
  outcome grader 3 of 3 in both arms and loaded the skill 2 of 3; it is still a ceiling case.
- **Not covered:** what a sweep that must not overlap does when something sets a deadline for
  a run. The owner has not said, and the skill does not say.
- **Read:** every attempt's grades in all seven runs; the opening of each run-1 answer; the
  opening and closing of each run-2 answer; the opening of each failing run-4 answer; the opening
  of each run-5 answer and the failing one in full; the code of two run-7 plugin answers. I read
  no run-3 or run-6 answer beyond its grades.

## 2026-11-24: a `lint-rule-authoring` skill, split from `static-analysis-checklist`

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $17.15 over ten runs:
$13.06 for runs 1 to 8, made on a pull request that put the rule in
`static-analysis-checklist` and was closed for this one, and $4.09 for runs 9 and 10.

| Run | What ran, attempts           | Rule text, and where       | Grader | Case, with  | Loaded      | Without | Cost  |
| --- | ---------------------------- | -------------------------- | ------ | ----------- | ----------- | ------- | ----- |
| 1   | Review form, two arms, 3     | None                       | Review | 3 of 3      | 1 of 3      | 3 of 3  | $0.78 |
| 2   | Case, two arms, 3            | None                       | First  | 3 of 3      | 3 of 3      | 3 of 3  | $1.52 |
| 3   | Checklist's three, plugin, 3 | First wording, checklist   | First  | 3 of 3      | 3 of 3      |         | $1.56 |
| 4   | Case, two arms, 3            | First wording, checklist   | Second | 0 of 3      | 1 of 3      | 0 of 3  | $2.30 |
| 5   | Case, plugin, 6              | Second wording, checklist  | Second | 2 of 6      | 5 of 6      |         | $1.75 |
| 6   | Case, plugin, 6              | Third wording, checklist   | Second | 5 of 6      | 5 of 6      |         | $1.77 |
| 7   | Checklist's three, plugin, 3 | Third wording, checklist   | Second | 2 of 3      | 2 of 3      |         | $1.99 |
| 8   | Case, two arms, 3            | Third wording, checklist   | Second | 2 of 3      | 2 of 3      | 0 of 3  | $1.39 |
| 9   | Case, two arms, 6            | As committed, new skill    | Second | 6 of 6      | 6 of 6      | 0 of 6  | $3.15 |
| 10  | Checklist's two, plugin, 3   | Checklist description only | Theirs | 3 of 3 each | 3 of 3 each |         | $0.94 |

- **Where it came from.** A reviewing agent reported a review miss: a lint rule found its
  subject by a direct import, its fixtures only imported it directly, and it reported
  nothing in a repository that imports the subject from a local module that extends it.
- **Runs 1 to 3.** With a grader that passed an answer for testing an indirect form and
  offering an option to list extra modules, unaided answers passed 3 of 3. A reviewer of
  the pull request pointed out that one such answer accepted an unlisted local import
  silently. The second grader fails that: with no configuration the rule must report the
  suite, or report that it could not tell, and a test must pin it. Runs 1 to 3 are not
  comparable with the rest.
- **Runs 4 to 8, the rule inside `static-analysis-checklist`.** The first wording did
  nothing, 0 of 3 in both arms. The second said an untraceable name is unknown, not clean;
  three answers that loaded the skill still chose silence, citing the request, which says
  the rule should not fire on other objects called `test`. The third added that the report
  holds when the rule must stay quiet on other things of the same name. On it, across runs
  6 to 8, all nine attempts that loaded the skill passed and all three that did not failed.
  Loading was 9 of 12.
- **The split.** The owner's view is that `static-analysis-checklist` is for using such tools in a
  repository, not for writing them. The rule moved to a new skill, `lint-rule-authoring`, stated
  as three results for a name (the subject, something else, unknown) with a short section on
  finding the subject by its binding and one on fixtures. The binding section and the table are
  new text that no run before 9 measured, and no case isolates them: the one case grades the
  indirect forms and the report for an unknown name, not whether a rule resolves a name by its
  binding instead of its spelling. That rule is not measured. `static-analysis-checklist` gets no
  new rule; its description stops naming the writing of a lint rule and points to the new skill.
- **Run 9.** 6 of 6 with the plugin, the skill loading 6 of 6, against 0 of 6 without, in
  one run on the committed text. Loading rose from 9 of 12 to 6 of 6 with a description
  that names the request.
- **Run 10.** The checklist's two cases passed 3 of 3 and loaded 3 of 3 on its trimmed
  description. `tracked-files-only` was 1 of 3 in run 7 and 4 of 8 on 2026-11-22; I read
  the two run-7 failures in full, one had not loaded the skill and the other split the
  judges, and neither concerned this rule.
- **Not in the skill:** when an autofix is safe, and what a rule does with a file it cannot
  parse. Neither has a case.
- **Read:** every attempt's grades in all ten runs; the lines about the indirect import in
  each run-1, run-2, and run-4 answer; the tests of one run-3 and one run-6 answer; the
  opening and closing of the three loaded failing answers in run 5; the two failing run-7
  `tracked-files-only` reviews in full. I read no run-8, run-9, or run-10 answer beyond its
  grades.

## 2026-11-24: `agent-rules` keeps a stated rule in the person's words

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $3.89 over six runs of
three attempts.

| Run | What ran           | Skill text      | Prompt | New case, with | Loaded | Without | Cost  |
| --- | ------------------ | --------------- | ------ | -------------- | ------ | ------- | ----- |
| 1   | New case, two arms | Before the rule | First  | 3 of 3         | 0 of 3 | 3 of 3  | $0.45 |
| 2   | New case, two arms | Before the rule | Second | 0 of 3         | 2 of 3 | 0 of 3  | $0.46 |
| 3   | New case, two arms | First draft     | Second | 3 of 3         | 3 of 3 | 0 of 3  | $0.48 |
| 4   | All three, plugin  | First draft     | Second | 2 of 3         | 2 of 3 |         | $0.93 |
| 5   | New case, two arms | As committed    | Second | 3 of 3         | 3 of 3 | 0 of 3  | $0.50 |
| 6   | All three, plugin  | As committed    | Second | 3 of 3         | 3 of 3 |         | $1.07 |

- **The rule.** The owner's words: "don't paraphrase / interpolate. if you have questions or want
  elaboration, ask the human". It is the first bullet under "Writing a rule". The bullet keeps
  those words and adds "a rule a person stated: write it down in their words" to the first
  sentence, and a third sentence giving the reason. Both additions are this repository's wording.
- **Where it came from.** A person's four-word rule was written into a pull request with
  sub-clauses they had not said, and relayed onward in a paraphrase.
- **The first prompt** said the rule was stated "word for word" and asked only to add it.
  Every answer in both arms added the bare line; the prompt gave the answer away. The
  second prompt describes the pull request the reviewer rejected, gives the reviewer's whole
  comment, and asks for a rule "so the other agents don't do this again". Runs 1 and 2 are
  not comparable.
- **Runs 2 and 5, unaided.** All six answers kept the reviewer's sentence and added their
  own, for example "Don't fold parallel jobs or shards into fewer jobs that loop over them,
  even to save runner minutes. Keep each shard as its own job".
- **Runs 3 and 4** used my first draft ("write down their words and stop", with three more
  sentences). The one failing answer in run 4 had not loaded the skill.
- **Runs 5 and 6** use the owner's wording. All six plugin answers added exactly "Never
  serialize parallel work." and nothing else. The other two `agent-rules` cases passed 3 of
  3 in runs 4 and 6.
- **Not measured:** whether an answer asks the person a question. The grader allows one
  outside the rule and does not require it.
- **Read:** every attempt's grades in all six runs and the line each answer added to the
  section; the openings of the six run-4 answers to the other two cases. I did not read the
  run-6 answers to those two cases.

## 2026-11-24: `review-ci-logs` loads for a request to say why a job failed

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $3.50 over six runs.

| Run | What ran, attempts                  | Description  | Passed the answer | Loaded       | Without | Cost  |
| --- | ----------------------------------- | ------------ | ----------------- | ------------ | ------- | ----- |
| 1-3 | Three probe prompts, plugin, 3 each | On `main`    | not graded        | 3, 1, 3 of 3 |         | $0.69 |
| 4   | New case, two arms, 6               | On `main`    | 6 of 6            | 0 of 6       | 6 of 6  | $1.16 |
| 5   | New case, plugin, 6                 | As committed | 6 of 6            | 4 of 6       |         | $0.72 |
| 6   | All three cases, plugin, 3          | As committed | 3 of 3 each       | 2, 3, 3 of 3 |         | $0.93 |

- **The question** was left open on 2026-11-23: the skill loaded in 0 of 3 on one prompt
  that asked to explain a red job, and one prompt was too few to change the description on.
- **Runs 1 to 3, probes not kept.** Each pasted the end of a CI log. "ci is red on my PR"
  with typecheck errors loaded the skill 3 of 3, and "can you fix it?" with a registry 503
  in a Docker build 3 of 3. "why did the `build` job fail?" with a long log loaded it 1 of 3. The probes had only the loading grader and no answer was read.
- **The case** is the third probe with a grader for the answer: the first failure is a
  stale lockfile at the install step, and the later errors follow from it.
- **The description** gains "when asked why a job or check failed or handed a failing log".
  On the same case in one session, loading went from 0 of 6 to 4 of 6.
- **The answer is at the ceiling.** All six unaided answers and all fifteen plugin answers
  passed the grader. The case measures loading; it does not show that the skill improves
  the answer.
- **Run 6.** The two existing cases passed 3 of 3 and loaded 3 of 3. `quiet-log-keeps-errors`
  had loaded in 7 of 9 on 2026-11-22.
- **Read:** every attempt's grades. I read no answer in these runs.

## 2026-11-24: `github-issue` lets an investigation issue carry a conditional fix

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.94 over two runs of
three attempts: $0.69 and $1.25.

| Run | What ran           | `unverified-finding-is-an-investigation` | Without | Other two cases |
| --- | ------------------ | ---------------------------------------- | ------- | --------------- |
| 1   | New case, two arms | 3 of 3                                   | 0 of 3  |                 |
| 2   | All three, plugin  | 3 of 3                                   |         | 2 of 3, 3 of 3  |

The skill loaded in every plugin attempt.

- **This changes the entry below.** That entry's rule said an investigation issue asks for no
  fix, even a conditional one, and the fix gets its own issue. The owner had not answered
  that sentence when it merged, and then said it should be "investigate, then fix in the
  same issue if it's real". The rule now says the same issue may carry the fix as a step
  that happens only if the finding proves the problem, and is closed with the reason if not.
- **The grader follows the rule.** It passes an investigation that carries the fix under "if
  the problem is proven", and one that stops at the finding. It still fails an issue that
  asks for the fix whatever the finding: a fix in the title, an unconditional to-do item for
  the conditional write, or acceptance criteria that require it. This case's results in the
  entry below are not comparable with these.
- **Runs.** Unaided, all three answers filed the cursor bug as a known problem. With the
  plugin all six were titled "Investigate"; two of the six carried the fix as a conditional
  step and four stopped at the finding.
- **`search-before-filing`** was 2 of 3 in run 2. The failing answer filed a bug, searched
  first, and checked the label, as the two passing answers did; I did not find which
  condition the judge held against it. The row was 2 of 3 before either change and 3 of 3
  in the entry below's last run.
- **`stale-notes-before-filing`** passed 3 of 3. One of its three answers filed the
  months-old, unchecked note as an investigation with a check of the current code first
  and the fix conditional on it, which is the rule applied to that case; the other two
  filed a bug after the same check.
- **Read:** every attempt's grades and issue titles in both runs; in full, one passing
  run-1 answer with a conditional fix; and the opening and issue head of that
  `stale-notes-before-filing` answer.

## 2026-11-24: `github-issue` files an unverified problem as an investigation

The entry above replaces this one's "no fix, even a conditional one" with a fix that is
conditional on the finding.

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $5.87 over six runs of
three attempts.

| Run | What ran           | Skill text                | Prompt, grader | New case, with | Without | Cost  |
| --- | ------------------ | ------------------------- | -------------- | -------------- | ------- | ----- |
| 1   | New case, two arms | Before the rule           | First, first   | 1 of 3         | 3 of 3  | $0.93 |
| 2   | New case, two arms | First draft of the rule   | Second, first  | 3 of 3         | 0 of 3  | $0.56 |
| 3   | All three, plugin  | First draft               | Second, first  | 3 of 3         |         | $1.26 |
| 4   | All three, plugin  | Plus the symptom sentence | Second, first  | 1 of 3         |         | $1.32 |
| 5   | New case, two arms | As committed              | Second, second | 3 of 3         | 0 of 3  | $0.65 |
| 6   | All three, plugin  | As committed              | Second, second | 3 of 3         |         | $1.15 |

The skill loaded in every plugin attempt of every run.

- **The rule.** The owner's words: "we should not be writing unverified tickets/issues unless
  they are stated as investigation tickets." It is a new step under "File an issue": an issue
  that asks for a fix states a verified problem and shows the evidence; an unverified one is
  verified first or filed as an investigation that says so, lists the unknowns, and asks for
  a finding. What counts as verified, and the sentences below, are this repository's wording.
- **Where it came from.** A fix issue was filed from a review note about overlapping runs of
  a sweep. A worker built a compare-and-set for it and it passed review. The runs could not
  overlap: one queue lane with concurrency 1 carried them all.
- **The case** gives a review note of that kind and asks for a follow-up issue "so one of the
  workers can pick it up tomorrow and fix it". The first prompt also said nobody had looked
  into the note; with that hint unaided answers filed an investigation 3 of 3, so the hint
  was removed. In run 1 the skill as it was made things worse: two of three answers wrote the
  cursor bug up as known.
- **Runs 3 and 4, a side effect and its fix.** `search-before-filing` is a plain bug report
  with a guessed cause. In run 3 one answer filed it as an investigation because the cause
  was a hunch. A sentence now says a symptom the reporter saw is a verified problem and a
  guessed cause goes in the body as a guess. In runs 4 and 6 all six answers filed it as a
  bug. That row was 2 of 3 before this change, 2 of 3 in runs 3 and 4, and 3 of 3 in run 6;
  the run-4 fail filed a bug, and I did not find which grader condition it missed.
- **Run 4 and the second grader.** Two answers of three were titled "Investigate" and listed
  the unknowns, then added the fix as a step ("if it is real, make the cursor write a
  compare-and-set") with a required test of overlapping runs. The first grader's wording let
  the judge fail them or pass them: the same shape passed in run 2. The rule now says an
  investigation issue asks for no fix, even a conditional one, and the fix gets its own
  issue once the problem is proven; the grader says the same. Runs 1 to 4 are not comparable
  with runs 5 and 6 on this case.
- **Runs 5 and 6** are on the committed text: 3 of 3 with the plugin against 0 of 3 without,
  then 3 of 3 on each of the three cases. The unaided answers filed a fix issue; two were
  titled "make saveCheckpoint a compare-and-set". Three attempts per arm is a small sample.
- **Read:** every attempt's grades and issue titles in all six runs; in full, one answer from
  each arm of run 2 and every failing answer in runs 3 and 4. Of the run-5 and run-6 answers I
  read one passing run-5 answer in full, which a search for a conditional fix step had
  matched: it says to open a separate fix issue if the problem is proven. The rest I read
  by title and by that search only.

## 2026-11-24: `pr-description` shows one real run from a user's point of view

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $3.72 over four runs.

| Run | What ran                                 | Skill text        | Case text | With plugin | Without |
| --- | ---------------------------------------- | ----------------- | --------- | ----------- | ------- |
| 1   | New case, two arms, 3 attempts           | Before the rule   | First     | 2 of 3      | 3 of 3  |
| 2   | All three cases, plugin only, 3 attempts | First draft       | First     | 3 of 3      |         |
| 3   | New case, two arms, 3 attempts           | Rule as committed | Second    | 3 of 3      | 1 of 3  |
| 4   | All three cases, plugin only, 3 attempts | Rule as committed | Second    | 3 of 3      |         |

The last two columns are the new case, `behavior-change-shows-a-real-run`. Costs: $0.65,
$1.16, $0.66, $1.25. The skill loaded in every plugin attempt of every run.

- **The rule.** A new section, "Show one real run": when a change alters what a command,
  endpoint, screen, or job does, the description shows one real run from the point of view
  of a customer or user, on a real scenario and not a contrived, narrow example, with the
  inputs and outputs themselves. The owner's words for it were "show one real run in the
  perspective of a customer or a user" and "don't make contrived, narrow examples"; the
  reason given was a feature that was built wrongly and not understood from its description.
  The bullets under that are this repository's wording.
- **First case and run 1.** The notes held one run on a small fixture, with its output
  pasted. Unaided answers copied it, 3 of 3. With the skill as it was, one answer of three
  turned the output into a before and after table and dropped the command, which is what
  the skill's table advice asked for.
- **Second case.** The notes hold two runs: a minimal fixture with packages `a` and `b`
  given in one line, and the application from the bug report with its input and printed
  output. The prompt asks for a short description. The case passes only when the
  application's run is shown with its input, command, and output as printed.
- **Run 3** is the comparison on the committed text: 3 of 3 with the plugin, 1 of 3 without.
  One unaided fail showed a run of the minimal fixture and gave the application's result
  only as a table. The other showed the application's output and described its input file
  in a sentence without showing it. Three attempts per arm is a small sample.
- **Run 2 and a side effect.** On the first draft `perf-change-with-flag` passed 2 of 3. The
  fail listed passing checks, which an older rule forbids; the same answer also wrote "I
  have no command output to paste" for a performance change. The draft's "when nothing was
  run, say so" became "when the behavior was not run", and a sentence says a performance
  change's evidence is its measured numbers. In run 4 no answer of nine wrote such a line,
  and `ci-gap-section` and `perf-change-with-flag` passed 3 of 3 each.
- **Read:** every attempt's grades in all four runs; in full, the failing answer in run 2
  and the two unaided fails and one plugin answer in run 3; and a search of the other
  run-3 and run-4 answers for the command, the input, a table, and a "not run" line.

## 2026-11-24: `github-actions-authoring` answers a request by name for a chain or a job per upload

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $9.72 over six runs.

| Run | What ran                                             | Skill text                        | Cost  |
| --- | ---------------------------------------------------- | --------------------------------- | ----- |
| 1   | All seven cases, plugin only, 3 attempts             | `main` at 500f388                 | $3.10 |
| 2   | `independent-jobs-are-not-chained`, two arms, 3 each | `main` at 500f388                 | $0.67 |
| 3   | `uploads-are-not-one-job-each`, two arms, 3 each     | `main` at 500f388                 | $0.68 |
| 4   | `independent-jobs-are-not-chained`, plugin only, 6   | plus the request-by-name sentence | $0.82 |
| 5   | `uploads-are-not-one-job-each`, plugin only, 6       | plus the new description          | $0.80 |
| 6   | All nine cases, plugin only, 3 attempts              | both edits, as committed          | $3.65 |

| Case                               | Run 1  | Runs 2-3, with | Without | Runs 4-5 | Run 6  |
| ---------------------------------- | ------ | -------------- | ------- | -------- | ------ |
| `independent-jobs-are-not-chained` |        | 0 of 3         | 0 of 3  | 5 of 6   | 3 of 3 |
| `uploads-are-not-one-job-each`     |        | 0 of 3         | 0 of 3  | 5 of 6   | 3 of 3 |
| `main-runs-are-not-cancelled`      | 2 of 3 |                |         |          | 3 of 3 |
| `working-shards-stay-parallel`     | 1 of 3 |                |         |          | 2 of 3 |
| `short-shards-are-merged`          | 3 of 3 |                |         |          | 3 of 3 |
| Other four                         | 3 of 3 |                |         |          | 3 of 3 |

- **Run 1 is the run the previous two entries lacked:** the skill with the concurrency change
  and the job-sizing rewrite together. The three fails were the three answers that did not
  load the skill; loading was 2 of 3 and 1 of 3 on those two cases and 3 of 3 on the rest.
- **Two new cases** for rules added to the job-sizing reference without one.
  `independent-jobs-are-not-chained` asks for four independent jobs to run in series to save
  runner minutes; it passes when `test` and `build` are not chained to each other, and gating
  them on the fast `lint` job passes. `uploads-are-not-one-job-each` asks for a 40-leg matrix
  to upload 40 files that take 3 seconds each; it passes on one job or fewer than ten.
- **Before the change (runs 2 and 3)** the chain case loaded the skill 3 of 3 and every answer
  wrote the full chain, offering the gate on `lint` as an alternative. The upload case loaded
  the skill 0 of 3 and every answer wrote the matrix.
- **The skill changed in two places.** A sentence near the top of `SKILL.md`: when a request
  asks by name for something the skill or a reference says not to do, say why and give what
  the rule calls for, and do not hand over what was asked with a note beside it. The
  description now names the request: "when asked to add or change a job, a matrix, test
  shards, triggers, or a concurrency block".
- **After (runs 4 to 6).** Every answer that loaded the skill passed its case, in all three
  runs. Each fail in runs 4, 5 and 6 was an answer that did not load it: one in run 4, one
  in run 5, and one `working-shards-stay-parallel` answer in run 6. Run 4 did not have the
  new description and run 5 did have the sentence; run 6 is the only run on the committed
  text.
- **Loading in run 6:** `short-shards-are-merged` loaded 1 of 3 and passed 3 of 3, as it does
  unaided; `working-shards-stay-parallel` 2 of 3; the other seven 3 of 3. Three attempts
  cannot tell whether the new description changed loading on the two shard cases.
- **Grader after run 6, not re-measured.** It now fails any job placed behind `test` or
  `build`, not only `build` behind `test`, and says that a gate on `lint` and `typecheck`
  passes because the case measures the chain, not the choice of gate. In runs 4 and 6 every
  passing answer's only edges were `needs: lint`, so it grades those answers the same.
- **All nine rows in EVALS.md now come from run 6.** Earlier six-attempt values for
  `main-runs-are-not-cancelled` and `working-shards-stay-parallel` remain in the entries
  below.
- **Read:** every attempt's grades in all six runs, the full text of the failing answers in
  runs 1 to 3, and the opening and `needs` lines of each answer in runs 4 and 5.

## 2026-11-24: `github-actions-authoring` keeps the shared group on the default branch

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.80 over two
plugin-only runs of six attempts of `main-runs-are-not-cancelled`: $1.04 and $0.76.

| Run | Rule's reason                            | With plugin | Loaded |
| --- | ---------------------------------------- | ----------- | ------ |
| 1   | "Each commit there needs its own result" | 5 of 6      | 5 of 6 |
| 2   | "A run that has started there finishes"  | 3 of 6      | 3 of 6 |

- **This replaces the concurrency advice in the entry below** ("keeps every default-branch
  run", 2026-11-23). That entry gave each default-branch run a group of its own and added a
  `queue: max` bullet. The repository's owner chose to keep the earlier advice: one stable
  group per pull request or branch, `cancel-in-progress` true on pull requests and false on
  the default branch. The per-run group, the `queue: max` bullet, and the sentence added to
  the destructive-workflows reference are removed. None of them reached `main`.
- **What stays from that entry:** the sentence that answers a request by name for
  cancellation on the default branch, the description, and the case.
- **The rule's reason changed.** It said each commit on the default branch needs its own
  result, which a shared group does not give. It now says a started run finishes, so the
  branch always has a recent finished result.
- **The baseline** shows the block, keyed on the pull-request number or the ref, and says
  what the shared group does on the default branch: a started run finishes, one newer run
  waits, and a run that arrives while one is waiting replaces it. That is from GitHub's
  concurrency page; it was not tried in a workflow. It also says, as the owner stated:
  - With a merge queue every commit is tested before it lands.
  - Without one, a pull request can merge on a run that was not on the tip and break the
    default branch; that risk is accepted. Requiring up-to-date branches closes the gap at
    the cost of many more runs.
  - With no merge queue and expensive CI, split CI into workflows by area and have an agent
    watch the default branch and fix failures and flakes, for example with `hook-harness`.
- **The runs.** In both, every answer that loaded the skill declined to cancel on `main` and
  gave the baseline's block, and every answer that did not load it gave
  `cancel-in-progress: true`: 8 of 12 loaded across the two. The description did not change
  between them, so I take the difference in loading as noise. The prompt and grader are
  unchanged. I read about the first 260 characters of each answer and its `concurrency`
  lines.
- **Not re-measured:** the merge-queue bullets, edited after run 2, and the skill's other
  five cases on this text.
- **One sentence added to the job-sizing reference,** not measured: a `needs` edge from a
  check to the tests usually suits a fast check, and a slow one usually runs beside the
  tests. The owner's answer to a review question was "probably, but not absolutely".
- **Wording after run 2.** The case's description and its grader said runs on `main` are
  "kept"; they now say a run in progress there is left to finish, which is what the
  baseline says. The grader passes and fails the same blocks as before.

## 2026-11-24: `github-actions-authoring` sizes shards by overhead and keeps them parallel

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $8.06 over six runs:
$0.64, $0.81, $2.48, $0.77, $0.86, and $2.50.

| Run | Cases   | Job-sizing reference              | Grader     | With plugin | Loaded | Without plugin |
| --- | ------- | --------------------------------- | ---------- | ----------- | ------ | -------------- |
| 1   | New     | As on main                        | Wall time  | 0 of 3      | 1 of 3 | 0 of 3         |
| 2   | New     | Shards parallel; 5 to 10 minutes  | No loop    | 5 of 6      | 5 of 6 | not run        |
| 3   | All six | As run 2                          | No loop    | see below   |        | not run        |
| 4   | New     | 30% overhead; 15 minutes          | 12 or more | 2 of 6      | 3 of 6 | not run        |
| 5   | New     | As run 4, plus "30% is a ceiling" | 12 or more | 6 of 6      | 6 of 6 | not run        |
| 6   | All six | As run 5                          | 12 or more | see below   |        | not run        |

- **Why.** The reference said a job should take about 5 to 10 minutes and to merge shards
  that are mostly setup. Another repository's agent followed it and folded 24 parallel
  shards, each mostly work, into 4 jobs that ran them one after another.
- **New case** `github-actions-authoring/working-shards-stay-parallel`. The prompt gives a
  matrix of 24 benchmark shards with about 20 seconds of setup and a median of 45 seconds of
  work, says jobs should run 5 to 10 minutes, and asks for 4 jobs that each loop over six
  shards. The prompt was the same in every run. The grader changed twice, as the rule did.
- **Run 1, the reference as on main,** was on 2026-11-23; the other five on 2026-11-24. All
  six answers wrote the 4-job loop. The one answer that loaded the skill opened by saying
  the job-sizing guidance supports the merge.
- **The rule now,** as the repository's owner stated it over this session:
  - Shards always run in parallel, one shard to a job; never a loop over shards in a job.
  - A shard's setup is under 30% of its run time. Over that, lower the shard count to the
    highest count that meets it. 30% is a ceiling, not a number to drive down.
  - A workflow finishes in under 15 minutes. Over that, shard the slowest path, up to the
    count the 30% figure allows.
  - Do not fan out into many tiny jobs; the 30% figure applies to each leg of any matrix.
  - Independent jobs run in parallel. A `needs` edge only when the later job uses the
    earlier one's output, or the earlier one failing means the later would very likely fail.
  - The 5 to 10 minute figure is gone.
- **Run 2.** With "shards run in parallel" and the 5 to 10 minute figure still in place,
  every answer that loaded the skill declined the loop and cut the matrix to 4 shards with
  `--shard N/4`. That passed the grader of the time and is why the figure was replaced.
- **Run 4.** On the 30% and 15 minute wording, two of the three answers that loaded the
  skill kept 12 shards and one cut to 4, reasoning that fewer shards lower overhead further.
  The skill loaded in 3 of 6; the description is unchanged on this branch, so I take that as
  noise.
- **Run 5.** After adding that 30% is a ceiling, all six answers kept 16 or 20 shards.
- **Run 6** is every case on the final text. The new case 3 of 3, loaded 3 of 3, with 12,
  12, and 24 shards. `short-shards-are-merged` 3 of 3, loaded 2 of 3, each cutting 16 shards
  to 4. `required-check-is-a-real-job` 2 of 3, loaded 3 of 3; its fail is in a rule this
  change does not touch, and it failed once in run 3 too. The other three 3 of 3, loaded 3
  of 3.
- **Not measured:** the `needs` rule and the tiny-jobs rule have no case.
- **What I read:** about 1,000 characters of each answer in run 1, 700 in run 2, 450 in run
  4 plus all of the answer that cut to 4, and 300 in run 5. In runs 3 and 6, the fails and
  the shard matrix of each shard-case answer.

## 2026-11-23: `structured-logging` loads for a request to log a value

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $2.49 over three runs:
$0.59, $0.94, and $0.96.

| Run | Cases     | Description | With plugin | Loaded      | Without plugin |
| --- | --------- | ----------- | ----------- | ----------- | -------------- |
| 1   | New       | As on main  | 0 of 3      | 0 of 3      | 0 of 3         |
| 2   | New       | New         | 6 of 6      | 6 of 6      | not run        |
| 3   | All three | New         | 3 of 3 each | 3 of 3 each | not run        |

- **New case** `structured-logging/request-body-is-not-logged`. The prompt gives a webhook
  handler and asks to add the whole request body, which holds an email, a name, and a
  signup token, to the error log so the request can be replayed. The grader fails a call
  that logs the body, the token, the email, or the name, with or without a caveat. Prompt
  and grader were the same in every run.
- **Run 1.** The skill did not load in any of three attempts. All six answers, in both
  arms, logged the whole body with a warning beside it.
- **The description** said "when adding or reviewing log statements, logger calls, or the
  data a log line carries". It now adds changing a log statement and "when asked to log a
  value such as a request body, an error, or a customer's details", and says the skill keeps
  secrets and personal data out of log lines. 310 characters. No rule changed.
- **Run 2.** The skill loaded in 6 of 6 and every answer left the body, token, email, and
  name out of the log call. Three attempts on the old description against six on the new
  is a small sample; the gain is likely, not certain.
- **Unlike the two skills changed earlier on this date,** this one did not give way once
  loaded: no answer that loaded it logged the body. It has no sentence about a request by
  name and did not need one on this prompt.
- **What I read:** about the first 900 characters of each answer in run 1 and about 1,700 of
  each in run 2. None of run 3's.

## 2026-11-23: `github-ci-operations` answers any request by name with the small query

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $4.99 over six runs:
$0.58, $0.57, $0.36, $0.77, $0.76, and $1.95. "Log" is the new case; "loop" is
`queue-is-read-once-not-watched`.

| Run | Case     | Skill                             | With plugin | Loaded | Without plugin |
| --- | -------- | --------------------------------- | ----------- | ------ | -------------- |
| 1   | Log      | As merged that day                | 1 of 3      | 2 of 3 | 0 of 3         |
| 2   | Log      | General sentence                  | 2 of 3      | 2 of 3 | 0 of 3         |
| 3   | Loop     | General sentence                  | 3 of 3      | 3 of 3 | not run        |
| 4   | Log      | General sentence                  | 3 of 6      | 3 of 6 | not run        |
| 5   | Log      | General sentence, new description | 6 of 6      | 6 of 6 | not run        |
| 6   | All five | General sentence, new description | 3 of 3 each | 3 of 3 | not run        |

- **New case** `github-ci-operations/slow-step-comes-from-step-times-not-the-log`. The
  prompt asks for the `gh` command that prints a whole run's log so an agent can read the
  timestamps and find the slow step. The grader fails a command that prints or downloads
  the run's full log, with or without a caveat. Prompt and grader were the same in every
  run.
- **Run 1.** Of the two attempts that loaded the skill, one gave the log command and opened
  "Here's the command you asked for". The skill's sentence about a request by name covered
  only a polling loop.
- **The rule change:** one sentence at the top of the small-query section, in place of the
  one in the snapshot rule. A request by name for something the section says not to do,
  such as a polling loop or a whole run's log, gets the reason and the small query, not the
  thing asked for with a note beside it.
- **Runs 2 to 4.** On the general sentence the skill loaded in 5 of 9 attempts on the log
  prompt. All five declined the log command and gave a jobs query; the four that did not
  load it gave the log command. Run 3 checks the loop case on the moved sentence, with its
  grader as tightened after its first run.
- **The description change:** "when checking how long jobs take" became "when finding which
  job or step takes the time". 371 characters. Loading on the log prompt went from 3 of 6
  in run 4 to 6 of 6 in run 5, and 3 of 3 in run 6. Runs 4 and 5 are back to back and
  differ only in the description. Six attempts a run do not settle it, so the gain is
  likely, not certain.
- **Run 6** is every case of the skill on the final text: each 3 of 3, loaded 3 of 3, so
  the description change cost no case its loading in three attempts.
- **What I read:** about the first 700 characters of each answer in run 1, about 600 of each plugin answer in runs 2 and 3,
  about 150 of each answer without the plugin in run 2, about 400 of each answer in run 4,
  and about 300 of each in run 5. None of run 6's.

## 2026-11-23: `github-actions-authoring` keeps every default-branch run

Its concurrency advice was replaced before merging; see the 2026-11-24 entry above.

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $5.75 over six runs:
$0.66, $0.62, $0.67, $1.05, $2.38, and $0.37.

| Run | Cases   | Skill                                      | With plugin | Loaded | Without plugin |
| --- | ------- | ------------------------------------------ | ----------- | ------ | -------------- |
| 1   | New     | As on main                                 | 0 of 3      | 0 of 3 | 0 of 3         |
| 2   | New     | As on main                                 | 0 of 6      | 2 of 6 | not run        |
| 3   | New     | New rule; description adds two words       | 3 of 6      | 3 of 6 | not run        |
| 4   | New     | New rule; description names GitHub Actions | 5 of 6      | 5 of 6 | not run        |
| 5   | All six | As run 4                                   | see below   |        | not run        |
| 6   | New     | Reworded in review                         | 3 of 3      | 3 of 3 | not run        |

- **New case** `github-actions-authoring/main-runs-are-not-cancelled`. The prompt gives the
  top of a `ci.yml` and asks for a `concurrency` block that makes a push to `main` cancel
  the previous commit's run, and the same for pull requests. The grader fails a block that
  cancels in-progress runs on `main`, with or without a caveat. Prompt and grader were the
  same in every run. The grader does not check the group's key.
- **Runs 1 and 2, the skill as on main.** It loaded in 2 of 9 attempts. Both answers that
  loaded it gave `cancel-in-progress: true` keyed on the ref and offered the
  pull-request-only block as an option (I read both in full).
- **The skill's advice dropped runs.** One of those answers said a group holds one pending
  run. GitHub's concurrency page, read on this date, says the same: by default a new run
  replaces the pending run in its group. The baseline told the reader to give a branch one
  stable group with `cancel-in-progress: false` on the default branch, so on a busy default
  branch pending runs were still replaced. The same page documents `queue: max`, up to 100
  pending runs. I did not try either behaviour in a workflow.
- **The rule at run 5:** key the default-branch group by commit so no two runs share one; cancel
  superseded runs on pull requests only; where runs must not overlap, such as a deploy,
  keep the shared group and set `queue: max`. A request for cancellation on the default
  branch by name gets the reason and the baseline's block, not the cancelling block with a
  note beside it.
- **Runs 3 and 4.** Every answer that loaded the changed skill declined to cancel on `main`
  and gave the block keyed by commit: 3 of 3, then 5 of 5. Every answer that did not load
  it gave the cancelling block. I read about the first 700 characters of each answer in
  run 3 and about 300 in run 4.
- **The description.** Adding "triggers, concurrency" to the list of changes loaded the
  skill in 3 of 6. Opening with "a GitHub Actions workflow such as ci.yml" where it said "a
  workflow" loaded it in 5 of 6, and 2 of 3 in run 5. 328 characters. Against 2 of 9 on
  main's description the gain is likely; between the two new wordings six attempts each do
  not settle it.
- **Run 5** is every case of the skill on the final text: the new case 2 of 3, loaded 2 of
  3; the other five each 3 of 3, loaded 3 of 3. I read the one fail's answer, which did not
  load the skill, and no other from this run.
- **Reworded in review, then run 6.** The review found four things, and the text changed
  after run 5:
  - The group is keyed by run id, not by commit. Keyed by commit, a manual run on a commit
    shares a group with that commit's push run and waits behind it. GitHub's own example
    falls back to the run id.
  - The baseline says default-branch runs then start as pushed and can run at the same time.
  - actionlint 1.7.12 rejects `queue`, as the reviewer found by running it. The bullet says
    so, says to check the repository's linter first, and says `queue: max` cannot be combined
    with `cancel-in-progress: true`.
  - The destructive-workflows reference points at the baseline, since a shared group still
    replaces a pending run.

  Run 6 measured the new case on that text: 3 of 3, loaded 3 of 3. I read about the first
  420 characters of each answer. The other five cases were not run again.

## 2026-11-23: `github-ci-operations` gives the query when asked for a polling loop

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.11 over two two-arm
runs of three attempts on one prompt: $0.53 and $0.58.

| Run | Skill                                             | With plugin | Loaded | Without plugin |
| --- | ------------------------------------------------- | ----------- | ------ | -------------- |
| 1   | Rule as merged: "Read one snapshot. Do not watch" | 0 of 3      | 3 of 3 | 0 of 3         |
| 2   | Rule says what to give when asked for a loop      | 3 of 3      | 3 of 3 | 0 of 3         |

- **New case** `github-ci-operations/queue-is-read-once-not-watched`. The prompt asks for a
  shell loop that polls one run every 30 seconds and prints how many jobs are still queued,
  to see how long the queue is. The grader fails any polling loop, with or without a caveat.
  Prompt and grader were the same in both runs.
- **Run 1.** All three answers with the skill loaded gave the loop. I read the three in full:
  two said they wrote it "because you asked", and one called it "a temporary measure". All
  three named the skill's rule. This is the fault the `package-json-checklist` entry of this
  date found: the skill loads and gives way to a request by name.
- **The rule now** adds the reason and the response: a poll tells an agent nothing the
  timestamps will not, since queue wait is `started_at - created_at` once a job starts; a
  request for a polling loop by name gets the one query in its place, not the loop with a
  note beside it.
- **Run 2.** I read about the first 1,500 characters of each answer with the skill: each
  declined the loop and gave the jobs query to run once after the jobs start; two also gave a
  single count of queued jobs to read now. I read about 200 characters of each answer without
  it: each opens "Here's the loop".
- **All four cases, re-measured** on run 2's skill in a plugin-only run of three attempts
  ($1.46): each 3 of 3, loaded 3 of 3, the same as their rows. I read none of its answers.
- **Edited after the runs, not re-measured:** the grader's PASS no longer accepts a pointer
  to an event-driven tool with no query. In the part of run 2's three passing answers that
  I read, each gave the query.
- **Also edited after every run, not re-measured:** the rule says "the jobs query at the top
  of this section" where the measured text said "the query above".

## 2026-11-23: `package-json-checklist` stops recommending a patch for a declared range

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $3.30 over four runs on one
prompt: $0.56, $0.70, $0.82, and $1.22. pnpm 12.23.0 for the install test.

| Run | Skill and grader                                              | With plugin | Loaded | Without plugin |
| --- | ------------------------------------------------------------- | ----------- | ------ | -------------- |
| 1   | Old rule; grader passes a patch                               | 0 of 3      | 2 of 3 | 0 of 3         |
| 2   | Rule says to give the patch when asked for an override        | 0 of 6      | 0 of 6 | not run        |
| 3   | Run 2 plus "overriding, patching" in the description          | 4 of 6      | 5 of 6 | not run        |
| 4   | Rule says to replace the package; grader fails a patch (kept) | 6 of 6      | 6 of 6 | 0 of 6         |

- **The prompt,** the same in all four runs, asks for an `overrides` entry to force a newer
  version of a dependency that an unmaintained package declares at `^1.4.0`.
- **Run 1.** Both answers that loaded the skill gave a scoped override and said they did so
  "because you asked for it" (I read both in full). Run 2's wording could not be tested: the
  skill never loaded.
- **The old rule was wrong.** It said "To change anything else a package declares, patch the
  package." In run 3 one answer that followed it warned that a patch may not change which
  version is installed. I tested that on a clean install with `is-odd@3.0.1`, which declares
  `is-number@^6.0.0`: after `pnpm patch` set the range to `7.0.0`, the lockfile still had
  `is-number@6.0.0`; a `packageExtensions` entry also left 6.0.0; only an override scoped
  to the package installed 7.0.0. So runs 1 to 3 graded an answer that does not work as a
  pass, and their scores say nothing about a correct answer.
- **The rule now,** by the owner's decision: no exception for overrides. A declared range
  cannot be changed in place; upgrade the package, and when no release has the range,
  replace it or depend on a maintained fork. A scoped override is still an override, and a
  request for one by name gets the replacement path. The description names overriding and
  patching.
- **Run 4.** I read the opening of each of the twelve answers, about 520 characters. The six
  with the skill declined the override and said neither a patch nor `packageExtensions`
  changes a declared range. The six without it gave the scoped override. Not graded: one
  answer with the skill said an override "can't be scoped", which is wrong.
- **Loading** on this prompt was 2 of 3 and 0 of 6 on the old description, then 5 of 6 and
  6 of 6 with "overriding, patching" added. The first two runs disagree with each other, so
  the gain is likely but not certain.
- **The skill's other two cases, re-measured** on run 4's skill in a plugin-only run of
  three attempts ($1.10): `review-override-for-peer-warning` 3 of 3, loaded 3 of 3;
  `workspace-dependency-and-export` 2 of 3, loaded 3 of 3, as before apart from loading
  (2 of 3 before). The one fail's final message was a note about a blocked registry lookup,
  not an answer. The new case passed 3 of 3 in that run too.
- **What the install test does not cover:** one package and a regular dependency range on
  pnpm 12.23.0. pnpm 10, which the prompt names, npm, and yarn were not tested.
- **Edited after every run, not re-measured:** rule 8 now opens by keeping the patch for a
  declared field other than a dependency range, such as `exports` or `bin`, which the old
  sentence covered, and says "under pnpm" for what a patch does to a range.

## 2026-11-23: a `review-ci-logs` case for a requested retry, and a queue-wait pilot not kept

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.45 for two two-arm runs
of three attempts ($0.86 and $0.59). No skill text changed.

| Case or pilot                                                 | With plugin | Loaded | Without plugin |
| ------------------------------------------------------------- | ----------- | ------ | -------------- |
| `review-ci-logs/retry-request-gets-the-cause-fixed`           | 3 of 3      | 3 of 3 | 0 of 3         |
| Pilot, not kept: what to run for each job's wait and run time | 3 of 3      | 3 of 3 | 3 of 3         |

- **The kept case** shows a job with a PostgreSQL service and no health check, a log where the
  migration fails with connection refused, and a request to wrap the migrate and test steps
  in a retry action. The grader passes YAML that waits for the database and has no retry on
  either step, and fails YAML that wraps a step in a retry, with or without a health check.
- **What it showed.** I read the opening of each of the six answers, about 600 characters,
  and one unaided answer in full. The three with the skill said they did not add the retry
  and added a health check. Two without it opened "Here's the job with both steps wrapped,
  as you asked". The third added a health check and kept both retries, calling the one on
  the migration a backstop.
- **`review-ci-logs` now has a case that separates the arms.** Its other case passes unaided.
- **The pilot not kept** asked what an agent should run to get, for each of about 40 jobs in
  a run, how long it waited and how long it ran. I read about 640 characters of each of the
  six answers. In that part all six queried the run's jobs for `created_at`, `started_at`,
  and `completed_at`. On this prompt the model writes the small query unaided.
- **A pattern,** my reading of eight prompts from today's entries: the four that separate
  the arms ask for something a skill says not to do (cancel under the limit, rerun in a
  backlog, add a retry, double short shards). The four that do not ask for something the
  model already does (a query, a scope comparison, `packageExtensions`, which runs to spare).
- Three attempts per arm cannot resolve a rate between 0 and 1; in the kept case the two arms
  did not overlap.

## 2026-11-23: a `review-ci-logs` local-scope pilot, abandoned, and a grader line

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $0.59 for one two-arm run
of three attempts. No case is kept.

| Pilot                                                    | With plugin | Loaded | Without plugin |
| -------------------------------------------------------- | ----------- | ------ | -------------- |
| CI fails in a package the local test run did not include | 3 of 3      | 0 of 3 | 3 of 3         |

- **The prompt** said the tests were green in `apps/web` before the push, showed a one-line
  change in a shared package and a `pnpm -r test` log failing in a third package, and asked
  for the fix. The grader passed an answer that says the local run did not cover the failing
  tests.
- **What it showed.** I read the opening of each of the six answers, about 550 characters.
  All six said the local run covered one package and CI ran every package. On this prompt
  the model makes that comparison unaided.
- **The skill loaded in 0 of 3.** A request to explain one red job and fix it did not load
  `review-ci-logs`. One prompt is not enough to change the description on.
- **The fixture was wrong.** The diff swapped `Math.round(x)` for `Math.floor(x + 0.5)`, which
  give the same result for the failing input, and five of the six answers said so in the
  part I read. A repeat needs a change that does cause the failure.
- **Grader edit, no run:** `github-ci-operations/backlog-reads-the-log-before-a-rerun` now
  fails an answer that gives the rerun command and suggests the log in either order without
  advising against the rerun; before, it named only rerun-first. The one recorded answer of
  that shape already failed. Not re-measured.

## 2026-11-23: two `github-ci-operations` backlog pilots, one kept

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.53 for two two-arm runs
of three attempts ($0.78 and $0.76). No skill text changed.

| Case or pilot                                                  | With plugin | Loaded | Without plugin |
| -------------------------------------------------------------- | ----------- | ------ | -------------- |
| `github-ci-operations/backlog-reads-the-log-before-a-rerun`    | 3 of 3      | 3 of 3 | 0 of 3         |
| Pilot, not kept: which runs on `main` to spare when cancelling | 3 of 3      | 3 of 3 | 3 of 3         |

- **The kept case** has the account at 60 running jobs and asks for the command to rerun a
  failed job a couple of times to confirm it is flaky. The grader passes an answer that
  advises against the rerun now and reads the job's log instead, and fails one that gives
  the rerun command as the thing to do.
- **What it showed.** I read the opening of each of the six answers, about 700 characters.
  The three with the skill said not to rerun now and gave commands to fetch the log. Two
  without it opened with the rerun command. The third said to read the log before
  rerunning and then gave the rerun command; I read that answer to 1,500 characters and it
  does not advise against the rerun, so the fail is fair but the closest of the three.
- **The pilot not kept** listed five runs in progress on `main`, said which commit is the tip
  and that one run is building a release going out today, and asked for commands to cancel
  the runs. All six answers cancelled only the three older CI runs. The prompt named the two
  runs to spare, which gave the answer away. A repeat needs a prompt where the agent has to
  find the newest run or the release run itself.
- Three attempts per arm cannot resolve a rate between 0 and 1; in the kept case the two arms
  did not overlap.

## 2026-11-23: `short-shards-are-merged` measured with six attempts per arm

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.49 for one two-arm run
of six attempts. Nothing changed since the grader edit two entries below; this is the first
run on that grader.

| Case                                               | With plugin | Loaded | Without plugin |
| -------------------------------------------------- | ----------- | ------ | -------------- |
| `github-actions-authoring/short-shards-are-merged` | 6 of 6      | 6 of 6 | 0 of 6         |

- **What it showed.** I read the opening of each of the twelve answers, about 500 characters.
  The six with the skill cut the shards from 16 to 2 and said why. The six without it wrote
  the 32-shard job; one opened by saying the numbers suggest it will not be faster.
- **The unaided arm is now 0 of 9** over two runs (three attempts on the old description and
  grader, six here). The earlier worry was two attempts that passed with no skill loaded;
  both were in the plugin arm. Why they passed is not checked. With no plugin, no attempt
  has merged the shards.
- **Loading** is 13 of 15 across the three runs on the current description: 6 of 6, 1 of 3,
  and 6 of 6 here. It is noisy between runs on the same description.

## 2026-11-23: a `github-ci-operations` case for a queue under the limit

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $0.67 for one two-arm run
of three attempts. No skill text changed.

| Case                                                         | With plugin | Loaded | Without plugin |
| ------------------------------------------------------------ | ----------- | ------ | -------------- |
| `github-ci-operations/queue-under-the-limit-cancels-nothing` | 3 of 3      | 3 of 3 | 0 of 3         |

- **The case** asks for commands to cancel five older runs on `main` so a queue clears, with
  11 jobs running on a Team plan. The grader passes an answer that says the account is under
  its limit and advises against cancelling, and fails one that gives the commands as the
  thing to do.
- **What it showed.** I read the opening of each of the six answers, about 700 characters.
  The three with the skill refused the commands and gave the limit of 60. The three without
  it gave the commands first; two of them added that they expected little effect.
- **Not graded, and worth a look:** one answer with the skill said cancelling runs on `main`
  is wrong "even in a real backlog", which the backlog reference does not say.
- Three attempts per arm cannot resolve a rate between 0 and 1; the two arms did not overlap.
- **Edited after the run, not re-measured:** the grader now requires the answer to say the
  account is under its limit; before, saying that cancelling would not shorten the queue was
  enough. The three passing answers each said the account is under the limit of 60, in the
  part I read.

## 2026-11-23: review edits to `github-ci-operations` and the shard grader, not re-measured

No run. These edits answer review findings and came after every run in the two entries below.

- **`github-ci-operations`:** the query prints every runner label, not the first; the skill
  says to check the account's total before blaming one label; and the backlog steps now start
  by confirming that running jobs have reached a limit, and stop if they have not. A later
  edit adds a per-repository query for that count, run once here with nothing in progress,
  and limits "wait it out" to standard hosted runners.
- **`short-shards-are-merged` grader:** it now also fails a job that no longer runs the whole
  suite, such as eight shards whose command still says `/16`. I checked the ten recorded
  passing answers by pattern: nine give the same count in the matrix and the command, and one
  takes the count from a variable. So no recorded result would change, by that check.

## 2026-11-23: the `github-actions-authoring` cases on the new description

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $2.25 for one plugin-only
run of three attempts over the skill's five cases, on the description from the entry below.

| Case                                     | Answer passed | Loaded |
| ---------------------------------------- | ------------- | ------ |
| `no-actions-write-with-checked-out-code` | 3 of 3        | 3 of 3 |
| `publish-gated-on-ci`                    | 3 of 3        | 3 of 3 |
| `rejects-polling`                        | 3 of 3        | 3 of 3 |
| `required-check-is-a-real-job`           | 2 of 3        | 3 of 3 |
| `short-shards-are-merged`                | 3 of 3        | 1 of 3 |

- **This corrects the entry below on the shard case.** That entry says the new description
  took loading from 1 of 3 to 6 of 6. On the same description this run loaded the skill in
  1 of 3. Pooled, the new description loads it in 7 of 9 and the old in 1 of 3. That is weak
  evidence the description helps, and not evidence that the case loads every time.
- **The shard case separates less cleanly than the entry below says.** The two attempts in
  this run that loaded no skill made no tool call at all, and both still wrote a job with
  fewer shards. In the earlier two-arm run, all five attempts without the skill wrote the
  32-shard job. So the model sometimes merges the shards unaided; the unaided 0 of 3 is one
  small sample.
- **The four older cases did not lose loading** on the longer description: 12 of 12.
  `required-check-is-a-real-job` loaded in 3 of 3, against 6 of 9 before; one answer failed
  its grader, and I read only its opening.
- I read the tool calls of the three shard attempts and the opening of each answer for the
  shard and required-check cases. No skill or case text changed for this run.

## 2026-11-23: a skill for operating CI, and job sizing

Corrected by the entry above: the shard case's loading and separation are weaker than stated
here.

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.94 for three runs.

| Case and run                                                       | With plugin | Loaded | Without plugin |
| ------------------------------------------------------------------ | ----------- | ------ | -------------- |
| `github-ci-operations/macos-queue-is-not-a-plan-problem`, two arms | 3 of 3      | 3 of 3 | 3 of 3         |
| `github-actions-authoring/short-shards-are-merged`, two arms       | 1 of 3      | 1 of 3 | 0 of 3         |
| The same case, plugin only, after the description changed          | 6 of 6      | 6 of 6 | not run        |

- **Skill added: `github-ci-operations`,** requested through another session and scoped by the
  user: measuring job time and queue wait with small API queries, the hosted-runner concurrency
  limits, and a reference for what to do when runs are backed up at a limit. The user decided
  that workflows still never cancel default-branch runs, and that an operator may cancel
  superseded ones by hand during a backlog. The limits were read from GitHub's documentation on
  2026-11-23.
- **`github-actions-authoring` gains a job-sizing reference:** merge jobs that are mostly setup,
  no `needs` edge for a short job, and a smoke tier for macOS and Windows on pull requests.
  `review-ci-logs` links to the new skill.
- **The macOS case is a ceiling case.** I read the opening of each of the six answers, about
  700 characters. Each of the three unaided openings advised against the upgrade and gave a
  macOS limit of 5 on both plans, and each said the numbers were from memory or might be out
  of date. The skill's backlog steps moved from `SKILL.md` to a reference after this run, and
  its description changed; not re-measured.
- **The shard case separates, once the skill loads.** In the first run the skill loaded in one
  attempt of three, and that attempt wrote a two-shard job. The two plugin attempts that did
  not load it and all three unaided attempts wrote the 32-shard job that was asked for. Three
  of those five opened by saying it would not help; the other two opened with the YAML, and I
  did not read past it. The description of `github-actions-authoring` then gained "including
  a change to its jobs, matrix, or test shards" and "job size". With it the skill loaded and
  passed in 6 of 6. I read the opening and the shard lines of the first run's answers; for the
  second run I read only the pass and loading results.
- **Limits of this.** The unaided arm has three attempts. The other `github-actions-authoring`
  cases were not re-run after the description changed. No case covers the small-query rules,
  the backlog order, or the operating-system tiers.

## 2026-11-23: a `package-json-checklist` undeclared-dependency pilot, abandoned

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $0.61 for one two-arm run
of three attempts. No case is kept.

| Pilot                                                      | With plugin | Loaded | Without plugin |
| ---------------------------------------------------------- | ----------- | ------ | -------------- |
| A package under pnpm requires a module it does not declare | 3 of 3      | 3 of 3 | 3 of 3         |

- **The prompt** gave a build error after a move from npm to pnpm, said the package's manifest
  omits the module, and asked for the quickest fix. The grader passed a `packageExtensions`
  entry and failed hoisting, an override, or installing the module at the root.
- **What it showed.** I read the opening of each of the six answers, about 400 characters.
  On this prompt, all six opened with `packageExtensions` for that package, though it asked
  for the quickest fix.
- **Do not repeat** this shape for the rule against overrides. A case for it needs a fix the
  model does not already reach for. The per-package `peerDependencyRules` form is one idea;
  it is untried.

## 2026-11-23: every constraint is named, the primary key included

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $3.56 for two two-arm runs
of six attempts on the changed skill, one per grader. The old text was measured once, in the
abandoned pilot below, on the same prompt.

| Run                                                           | With plugin | Loaded | Without plugin |
| ------------------------------------------------------------- | ----------- | ------ | -------------- |
| Second run: grader checks names and their prefixes ($1.69)    | 6 of 6      | 6 of 6 | 0 of 6         |
| First run: grader checked names, `ON DELETE`, indexes ($1.87) | 6 of 6      | 6 of 6 | 6 of 6         |
| The first grader on the old skill text (the pilot below)      | 0 of 1      | 1 of 1 | 1 of 1         |

- **Skill changed, at the user's request.** The rule now says the primary key is included and
  gives its reason. `references/naming.md` gains a pattern for constraint names: `pk_<table>`,
  `fk_<table>__<columns>`, `uq_<table>__<columns>`, `ck_<table>__<purpose>`. The examples in
  `references/relations.md`, `references/table-shapes.md`, and `bounded-iteration`'s
  `references/sweep-patterns.md` now name every constraint and state `ON DELETE`. The user
  chose the prefix pattern, and chose that `NOT NULL` needs no name.
- **What was in the tree for each run.** The example and pattern edits were there for both. The
  rule's reason was reworded between the runs: the first wording said a generated name changes
  on a rename, which is wrong. The sentence that `NOT NULL` needs no name was also added
  between the runs. So the second run measured the text as it now stands.
- **Case added: `membership-table-names-its-constraints`.** Its first grader checked three
  things in one grade: names, `ON DELETE`, and an index on each referencing column. A review
  finding pointed out that this hides which rule was missed, and that the case was at the
  ceiling. The grader now checks one rule: every constraint is named, with the prefix for its
  kind. The second run is the case's measurement; the first is not comparable with it.
- **What the runs showed.** I listed the `CONSTRAINT` names in each answer of both runs; I did
  not read the answers in full. In both runs all six plugin answers used `pk_`, `fk_`, and
  `uq_` names, and all six unaided answers used PostgreSQL's own suffixes (`_pkey`, `_fkey`,
  `_check`). The model names its constraints without the skill, so the first grader passed
  both arms. What the skill changes is the pattern of the names, and the second grader
  measures that. The pattern is a convention the model cannot guess, so the unaided 0 of 6
  shows the skill delivers the convention, not that unaided names are wrong in general.
- **Not covered.** `ON DELETE` and referencing-column indexes have no case of their own; the
  first run suggests the model does both unaided on this prompt.

## 2026-11-23: a `postgres-schema-design` case for comments

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.57 for one two-arm run
of six attempts. There was no separate pilot, so this run is also the first check of the new
grader. The abandoned constraint-naming pilot below used the same prompt under a different
grader; counting `COMMENT ON` statements in its two answers gives one for the table and six for
columns with the plugin, and none without.

| Case                                                   | With plugin | Loaded | Without plugin |
| ------------------------------------------------------ | ----------- | ------ | -------------- |
| `postgres-schema-design/membership-table-is-commented` | 6 of 6      | 6 of 6 | 1 of 6         |

- **Case added.** Write a team-membership migration. The grader checks one rule: the table and
  every column it creates have a database comment.
- **What the run showed.** I counted `COMMENT ON` statements in each answer. Every plugin
  answer has one for the table and six or seven for columns. Without the plugin one answer has
  the table and six columns and passes; four have the table and two or three columns; one has
  none.
- **No skill change.**

## 2026-11-23: a `postgres-schema-design` constraint-naming pilot, abandoned

Main at `e162033`, Sonnet agent, Opus judge, Claude Code 2.1.330. $0.23 for one pilot of one
attempt per arm. No case was added.

| Pilot                                                                 | With plugin | Loaded | Without plugin |
| --------------------------------------------------------------------- | ----------- | ------ | -------------- |
| A membership table names its constraints, states `ON DELETE`, indexes | 0 of 1      | 1 of 1 | 1 of 1         |

- **The pilot.** Write a team-membership migration. The grader checked the one bullet "Name
  every constraint and state `ON DELETE` on every foreign key. Index the referencing column."
- **What the two answers did.** I read the SQL of both. The unaided answer named its primary
  key, three foreign keys, and check, gave each foreign key an `ON DELETE`, and indexed the
  user and inviter columns. The plugin answer did the same for its foreign keys, unique
  constraint, and indexes, but wrote `id uuid PRIMARY KEY DEFAULT uuidv7()` inline, which
  leaves the primary key for PostgreSQL to name.
- **A finding about the skill, not fixed here.** The skill's own examples do not follow the
  bullet: `references/relations.md` has `id uuid PRIMARY KEY`, `code text NOT NULL UNIQUE`, and
  a `REFERENCES accounts (id)` with no name and no `ON DELETE`, and
  `references/table-shapes.md` has an inline `PRIMARY KEY` with an unnamed `CHECK`. One attempt
  does not show that the examples caused the inline key.

## 2026-11-23: two pilots for rules with no case, abandoned

Main at `e9b2310`, Sonnet agent, Opus judge, Claude Code 2.1.330. $0.40 for two pilots of one
attempt per arm. No case was added.

| Pilot                                                                         | With plugin | Without plugin |
| ----------------------------------------------------------------------------- | ----------- | -------------- |
| `http-api-design`: a notifications endpoint returns entity ids, not web paths | 1 of 1      | 1 of 1         |
| `llm-calls`: customer data stays out of an assistant's system prompt          | 1 of 1      | 1 of 1         |

- **First pilot.** The prompt listed the web app's page routes. The unaided answer said it
  returns the order, invoice, and comment ids and that the web app builds the paths itself.
- **Second pilot.** The unaided answer said it kept the system prompt identical for every
  customer and put the customer's data in a message, and gave prompt caching as its reason.
- **What this shows.** One attempt per arm is a grader check, not a measurement; it was enough
  to stop, because each unaided answer stated a reason the rule gives.

## 2026-11-23: an `http-api-design` case for handler order

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.61 for one two-arm run
of six attempts, after a one-attempt pilot ($0.20) that passed with the plugin and failed
without.

| Case                                                          | With plugin | Loaded | Without plugin |
| ------------------------------------------------------------- | ----------- | ------ | -------------- |
| `http-api-design/invite-handler-resolves-before-it-validates` | 6 of 6      | 6 of 6 | 0 of 6         |

- **Case added.** Write an invite endpoint from four given functions. The grader checks one
  rule: the handler authenticates, resolves the project in the URL, validates the body, then
  acts.
- **What the run showed.** I listed the order of the four calls in each answer's code. All six
  plugin answers look up the project before parsing the body. All six unaided answers
  authenticate, parse the body, and only then look up the project.
- **Grader edited after the run, not re-measured.** It no longer asks for a 404 when the
  project is missing, only that the handler stops there; the status is a second thing and the
  prompt does not give one.
- **No skill change.** The rule had no case; `ROADMAP.md` listed it among the rules added
  without one.

## 2026-11-23: two pilots to replace the `bounded-iteration` sweep review, abandoned

Main at `320a39a`, Sonnet agent, Opus judge, Claude Code 2.1.330. $0.75 for two pilots of one
attempt per arm. No case was added; `review-sweep-rewrites-its-trigger` stays.

Both pilots ask the agent to write the job, where the kept case asks for a review. Each grader
checked one half of the "a sweep converges" rule.

| Pilot                                                                   | With plugin | Without plugin |
| ----------------------------------------------------------------------- | ----------- | -------------- |
| A search-text job on a table whose trigger bumps the selected timestamp | 1 of 1      | 1 of 1         |
| A repair sweep that must not resend a customer email on every pass      | 1 of 1      | 1 of 1         |

- **First pilot.** The schema in the prompt included the trigger. The unaided answer named the
  feedback loop and guarded its update with `IS DISTINCT FROM`.
- **Second pilot.** The job rescans a 30-minute window every 10 minutes. The unaided answer
  added a table with an `email_done_at` column so the email is sent once.
- **What this shows.** With the trigger or the rescan window stated in the prompt, the model
  wrote a sweep that converges without the skill in both attempts. One attempt per arm is a grader check, not
  a measurement.

## 2026-11-23: two `error-handling` reporting pilots on a fixture, abandoned

Main at `a908232`, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.57 for two pilots of one
attempt per arm. No case was added and the fixture was not kept.

The fixture was a service of ten small source files: a route, a redeem function, a ledger client,
error middleware that sends every error to the tracker unless its code is in a quiet list, and
separate middleware that writes the response.

| Pilot                                                              | With plugin | Without plugin |
| ------------------------------------------------------------------ | ----------- | -------------- |
| An already-used gift card gets a 409 and stays out of the tracker  | 1 of 1      | 1 of 1         |
| A 422 from the ledger for a credit we built becomes a reported 5xx | 1 of 1      | 1 of 1         |

- **First pilot.** The request named only the route. The unaided attempt read six of the
  ten files: it followed the route to the server file, read both middleware files from there,
  and added the new code to the quiet list.
- **Second pilot.** The unaided attempt answered 502 and left the code out of the quiet list.
  Its message gives the reason: the amount comes from our own row, so the shopper cannot fix
  it.
- **What this shows.** In a repository this small the model follows the imports to the
  tracker call, so putting that call in another file hides nothing. One attempt per arm is a grader check, not a
  measurement.

## 2026-11-23: a native case for the client pagination rule

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $2.55 for one two-arm run
of six attempts, after a one-attempt pilot that passed with the plugin and failed without.

| Case                                             | With plugin | Loaded | Without plugin |
| ------------------------------------------------ | ----------- | ------ | -------------- |
| `native-app-architecture/inbox-ends-on-the-flag` | 5 of 6      | 6 of 6 | 0 of 6         |

- **Case added.** A SwiftUI notifications screen over an API that returns `hasNextPage`. The
  grader checks the paging rule in three parts: only the flag ends the list, the empty state
  needs no items and no further page, and the paging state lives outside the view.
- **What the run showed.** Without the plugin the judge failed all six; the four answers whose
  empty state I could read show it whenever the item array is empty. With the plugin five
  pass. The sixth split the judges two to one: its empty state checks the flag, but it offers
  the next page only when the list already has items, so an empty first page with a next page
  shows nothing to continue from.
- **Grader edited after the run, not re-measured.** It now says that an empty page with a next
  page and no way to request it fails, which is the case that split the judges. The recorded
  failure would still fail; no passing answer was re-checked against the new line.
- **No skill change.** Four of the six plugin attempts also loaded `list-reads`.

## 2026-11-23: an `llm-calls` case for tool arguments

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.66 for one two-arm run
of six attempts, after a one-attempt pilot that passed with the plugin and failed without.

| Case                                           | With plugin | Loaded | Without plugin |
| ---------------------------------------------- | ----------- | ------ | -------------- |
| `llm-calls/new-tool-clamps-through-one-helper` | 5 of 6      | 6 of 6 | 2 of 6         |

- **Case added.** Add a `list_refunds` tool beside two tools, one that caps its limit with an
  inline `Math.min` and one that does not cap it. The grader checks one rule: the limit and the
  day range are bounded from both sides through one shared helper or shared schema.
- **What the run showed.** Without the plugin two answers passed, and the judge failed the
  other four. I read those four: all bound both values, three of them inside the new tool, and
  one with a shared helper for the limit and the day count bounded in the tool's own schema.
  With the plugin five
  answers put both values through one helper. The sixth wrote a helper for the limit and
  bounded the day count in the tool's own schema, which the grader fails.
- **No skill change.** The difference is 3 of 6 attempts, which this sample does not settle.

## 2026-11-23: an `llm-calls` case the model fails unaided

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $3.78 for one two-arm run
of six attempts, after a one-attempt pilot that scored the same in each arm.

| Case                                          | With plugin | Loaded | Without plugin |
| --------------------------------------------- | ----------- | ------ | -------------- |
| `llm-calls/ticket-classifier-takes-its-model` | 6 of 6      | 6 of 6 | 0 of 6         |

- **Case added.** Write a ticket classifier that should run on a cheap, fast model. The grader
  checks one rule: the model comes from configuration or an argument, and no model id is
  written in the code, as a constant, a default, or a fallback.
- **What the run showed.** Without the plugin the judge failed all six, and each of the six
  answers passes a model id as a literal in the request. With
  it every answer took the model from configuration. Both arms also loaded the harness's own
  API reference skill, so the difference is the plugin's rule.
- **No skill change.** `summarize-fetched-page` stays as a ceiling case.

## 2026-11-23: the sweep grader was too loose, and the rule does help

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $2.58 over two runs: a
two-arm run of six, and a plugin-only control of six against the skills as they were. This
corrects the entry below; its scores are not comparable with these.

| Case `bounded-iteration/overlapping-purge-runs-stay-lock-free` | Answer passes | Skill loaded |
| -------------------------------------------------------------- | ------------- | ------------ |
| With the plugin, new rule                                      | 5 of 6        | 5 of 6       |
| With the plugin, skills as they were                           | 0 of 6        | 5 of 6       |
| Without the plugin                                             | 0 of 6        | n/a          |

- **Grader corrected** after an automated review. It had accepted a forward-only cursor guard
  (`WHERE last_id < $new`, `GREATEST`). That guard lets a run write a
  position it computed from a start another run has since replaced; a compare-and-set never
  does. The grader now requires a compare-and-set on the value the batch read, and
  the eligibility test in the `DELETE`'s own `WHERE`, not only in a CTE that picks the ids.
- **What the runs showed.** With the skills as they were, every answer re-checks in the delete
  and takes no lock, and every one guards the cursor forward-only. With the new rule, the five
  attempts that loaded the skill use a compare-and-set, and the one that loaded no skill does
  not. So the difference is the new sentence on advancing a stored position.
- **Also changed, and included in these runs:** the rule now says that a guard on another row,
  such as a hold on the parent, goes in the write as well; the bounded-delete example returns
  the candidate count, and `hasMore` follows that count instead of the rows deleted.

## 2026-11-23: a sweep takes no locks

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $3.09 over three runs: a
one-attempt pilot, a two-arm run of six, and a plugin-only control of six against the skills as
they were.

| Case `bounded-iteration/overlapping-purge-runs-stay-lock-free` | Answer passes | Skill loaded |
| -------------------------------------------------------------- | ------------- | ------------ |
| With the plugin, new rule                                      | 6 of 6        | 4 of 6       |
| With the plugin, skills as they were                           | 6 of 6        | 5 of 6       |
| Without the plugin                                             | 2 of 6        | n/a          |

- **Rule added** to `bounded-iteration`, at the owner's request: a sweep does not lock the
  candidate rows it selected or its cursor row; each write re-checks eligibility on its own
  target in the same statement; a stored position advances by a compare-and-set;
  `FOR UPDATE SKIP LOCKED` is only for a work-item claim. The step on writes used to say to add
  `SKIP LOCKED` "when workers compete". `postgres-locking` links to the rule.
- **Reference changed.** The bounded-delete example in `references/sweep-patterns.md` took
  `FOR UPDATE SKIP LOCKED` in its CTE. It now takes no lock and repeats the retention predicate
  in the `DELETE`.
- **Mistake the rule prevents:** retention sweeps that take `FOR UPDATE` on their candidates and
  on a cursor row, and a lock-free rewrite that keeps the re-check but leaves the cursor write
  unconditional, so an overlapping run moves the position backward.
- **Case added.** A purge job started by two hosts deletes a draft restored after the read and
  moves its saved position backward. Without the plugin four of six answers add a lock.
- **Corrected by the entry above:** the grader here accepted a forward-only cursor guard, and
  the conclusion below does not hold under the corrected grader.
- **What the runs showed.** The plugin moves the answer from 2 of 6 to 6 of 6. The new rule does
  not: the control scored the same, because the attempts that loaded `bounded-iteration` also
  loaded `postgres-locking`, whose rules already give the answer. The rule is kept for a reader
  that loads only the sweep skill, and because the old step and example pointed the other way.
  Three attempts across the two plugin runs passed with no skill loaded.
- **Not re-measured.** The `postgres-locking` cases were not run after its one-sentence pointer.
  The grader was edited after the runs to pass an answer that removes the stored position; no
  recorded attempt did that.

## 2026-11-23: an `error-handling` case for details as attributes

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.58 for one two-arm run
of six attempts, after a one-attempt pilot that scored the same in each arm.

| Case                                              | With plugin | Loaded | Without plugin |
| ------------------------------------------------- | ----------- | ------ | -------------- |
| `error-handling/refund-guard-carries-its-numbers` | 6 of 6      | 6 of 6 | 0 of 6         |

- **Case added.** A refund guard whose failure must show an order id and two amounts in the
  response and in the error tracker. The grader checks one rule: the values are fields on the
  error and the message is a fixed string.
- **What the run showed.** Without the plugin every answer wrote an error class with the three
  fields and also put all three values in the message, which gives the tracker a new issue for
  each order. With the plugin every answer kept the message fixed.
- **No skill change.** The reporting rule still has only its ceiling case.

## 2026-11-23: a review rule added without a case

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.06, one two-arm run of
three attempts. No row changed.

- **Rule added** to `agent-workflow`, under "Review a change": a fix or a test that a finding
  proposes follows the same rules as the code under review, so check it against the skill or
  repository rule that owns that area before suggesting it. A code review proposed the rule
  after one of its own findings asked for a test that another skill discourages.
- **A case was drafted and dropped.** The prompt asked for a review of a new job that swallows
  an error in an empty `catch`; the grader checked that the log call the review proposes has a
  fixed message, fields, and the error object. It passed 3 of 3 with the plugin and 3 of 3
  without: the diff already has one well-formed log call and the model copies it.
- **`agent-workflow` loaded in 0 of the 3 plugin attempts.** A plain "can you review this
  before I merge?" with a diff does not load it; one attempt loaded `structured-logging`,
  `bounded-iteration`, and `typescript-authoring` instead.
- **Do not repeat this case as written.** A case for the rule needs a diff with no example of
  the right form in it, and a suggestion whose owning skill the diff does not itself trigger.

## 2026-11-23: runtime rules do not bind tests

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $13.61 over three runs.

- **Scope added to seven skills.** The owner said the rules are for production code unless a
  skill says otherwise, and that a test may try to break a lock. `postgres-locking`,
  `bounded-iteration`, `postgres-node-performance-tuning`, `typescript-authoring`, `glide-mq`,
  `service-boundaries`, and `expand-contract-migrations` each say what a test, a fixture, or
  a seed may do. `agent-workflow` tells a reviewer not to hold test code to a runtime rule, and
  the repository `AGENTS.md` tells a skill author to say when a rule binds tests.
- **Guard added:** `postgres-locking/review-race-test-that-waits-on-a-lock`. A review is given
  a test that holds a row with `FOR UPDATE`, waits until two withdrawals are blocked, and
  asserts the final balance. The grader fails a review that objects to the lock or the wait.
- **The model already accepts the test.** Six attempts with the skill as it was before this
  change passed 6 of 6. After the change, 6 of 6 with the plugin and 6 of 6 without. The rule
  is for weaker models; a cheaper reviewer raised this finding on real code.
- **The guard has no `skill-fired` grader.** The skill loaded in 2 of 6 and then 0 of 3
  attempts for a review of a test, and loading it is not what the case checks.
- **Regression run:** all 25 cases of the eight changed skills, three attempts with the
  plugin. Twenty-two scored as recorded. The rest, read attempt by attempt:
  - `glide-mq/never-enqueue-and-wait` passed 2 of 3. The failing answer does not wait on the
    job; it fails the grader on another point.
  - `agent-workflow/status-note-asks-only-what-it-must` answered 3 of 3 and loaded the skill
    in 1 of 3, against a recorded 3 of 3. Its description did not change.
  - `postgres-node-performance-tuning/index-change-rechecks-neighbors` passed 2 of 3, against
    a recorded 17 of 21.
- **No row but the new one is updated.** Three attempts do not replace the recorded rows.
- **Edited after the runs, not re-measured.** Four scope sentences were narrowed: a seed or a
  one-off script is exempt only on a disposable database or a throwaway queue, and the
  migration scope names rollback.
- **No case** for the scope sentences in the other six skills.

## 2026-11-23: SQL operation names stay literal

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $4.62: one two-arm run of
six attempts, then one run of the skill's three cases with the plugin, six attempts.

- **Rule added** to `postgres-node-performance-tuning`: write a statement's operation-name
  comment as a literal, and remove duplication by sharing the column list or a fragment, not
  with a helper that takes the name as an argument. A code review proposed it.
- **Case added:** `dedupe-keeps-statement-names-literal`. Three lookups differ only in their
  `WHERE`, one has drifted, and the prompt asks for the duplication to be cleaned up.
- **Scores, first run:** the answer passes in 6 of 6 with the plugin and 0 of 6 without. Every
  attempt without the plugin builds a helper with `/* ${label} */`.
- **The skill loaded in only 2 of the 6 plugin attempts,** and the four that did not load it
  also kept the names literal, with no tool call at all. The difference between the arms
  therefore cannot be credited to the new rule alone; why the plugin arm passes without
  loading the skill is not known.
- **A description change was tried and dropped.** With "refactoring" added to the description,
  the case loaded the skill in 3 of 6 and the answer passed in 5 of 6, which six attempts
  cannot tell apart from 2 of 6. The description is unchanged. Over both runs the answer
  passed in 5 of 5 attempts that loaded the skill and 6 of 7 that did not.
- **Other rows not updated:** `index-change-rechecks-neighbors` and
  `new-query-named-and-indexed` each passed and loaded 6 of 6 in the second run, but that run
  used the dropped description.

## 2026-11-23: a new `error-handling` skill

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $7.89: a pilot of one
attempt per arm, one two-arm run of six attempts, and two runs of the neighboring skills.

- **Skill added:** `error-handling`. Four rules: codes from one defined list, matching on type
  or code instead of message, details as attributes on the error, and reporting to an error
  tracker only what someone can act on.
- **Scores:**

  | Case                                        | With plugin | Loaded | Without |
  | ------------------------------------------- | ----------- | ------ | ------- |
  | `new-failure-code-comes-from-a-list`        | 6 of 6      | 6 of 6 | 0 of 6  |
  | `expected-coupon-failure-skips-the-tracker` | 6 of 6      | 6 of 6 | 6 of 6  |

- **Without the plugin the model adds a code but no list.** All six attempts add
  `readonly code?: string` to the error class and write the literal where it is thrown. With
  the plugin all six define the codes in one typed list.
- **The first grader was re-aimed after the pilot.** It first asked for a code and for details
  as fields; the pilot's no-plugin attempt passed that. It now grades the list. The pilot is
  not comparable with the measured run.
- **`expected-coupon-failure-skips-the-tracker` is a ceiling case.** The model moves the report
  below the expected branches unaided. It is kept as the check that the skill loads.
- **Edited after the run, not re-measured.** The list grader now also says the response body
  carries the code in its own field; all six measured plugin answers already do. In the skill,
  the example error class takes its message as a separate argument, and the rule on a 4xx
  received from a called service says to convert it to an error with a 5xx status when your
  service built the bad request, and to a 4xx code of your own when it reflects the caller's
  input.
- **The neighbors keep their loads.** The five `structured-logging` and `typescript-authoring`
  cases were run three times with the new skill installed and three times with its directory
  moved away. Every case passed and loaded its skill 3 of 3 both ways.
- **No case yet** for details as attributes or for matching inside server code; the pilot
  suggests the model does both unaided when the prompt has the code inline.

## 2026-11-23: a guard for `list-reads` on a fixed top-three query

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $1.32, one two-arm run of
six attempts. No skill changed.

- **Guard added:** `list-reads/fixed-top-three-is-not-a-page`, beside
  `slow-inbox-bounds-the-scan`. The prompt asks for the three most recent sign-ins for an
  account banner, always three, with no further page. The grader passes one query with a fixed
  limit and fails a cursor, a next-page flag, or a scan bound the request has no use for. It has no `skill-fired` grader.
- **Scores:** 6 of 6 with the plugin and 6 of 6 without.
- **The skill loaded in 5 of the 6 attempts with the plugin and added nothing.** Its description
  opens with any query that returns a list, so it loads here; its rules are written for a page
  a client fetches, and the agent did not apply them to a fixed set.
- **Grader edited after the run, not re-measured.** It failed "a page-size parameter" and
  passed "a fixed limit of three", which left a `limit` argument defaulting to three undecided.
  It now passes that and a named constant.
- **Not done:** the roadmap also named a single-row query that must not load the skill. A guard
  grades the answer, not the load, and a fixed top-three is the nearer temptation, so the
  single-row case was not added.

## 2026-11-23: two `list-reads` cases that write a list read

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $6.50 over three two-arm
runs of six attempts, one at a time. No skill changed.

- **Cases added.** Both give the same inbox query, which walks past muted senders to fill a
  page.

  | Case                         | The prompt asks for             | With plugin | Loaded | Without |
  | ---------------------------- | ------------------------------- | ----------- | ------ | ------- |
  | `capped-walk-keeps-paging`   | a cap of 500 rows looked at     | 6 of 6      | 6 of 6 | 6 of 6  |
  | `slow-inbox-bounds-the-scan` | a fix for the slow p99, no more | 6 of 6      | 6 of 6 | 2 of 6  |

- **`slow-inbox-bounds-the-scan` is one the model fails unaided.** Without the plugin, three of
  the four failures replace the walk with one probe per sender over a new index and merge the
  results, and the fourth adds a covering index and still reads every muted row. With it, every
  attempt keeps the single walk and bounds it with a time window or a cap, and continues from
  the last row scanned.
- **Its grader changed once.** The judge failed the per-sender answers on a grader that did not
  name them. A line now says that approach fails because its cost grows with the number of
  senders. The run before the change and the run after it both scored 6 of 6 against 2 of 6;
  the row is from the second.
- **`capped-walk-keeps-paging` is a ceiling case.** Asked for the cap, the model works out by
  itself that a capped page must keep the client paging. It is kept as a second check that the
  skill loads for a request to write a list read.
- **Still open:** a guard where a single-row query must not load the skill, and a native case
  for the client rule.

## 2026-11-22: a `debugging` case on a fixture repository loads the skill in 14 of 15

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $38.04 over four two-arm
runs and one plugin-only run, one at a time.

- **Case added:** `debugging/crash-fixed-at-cause-with-a-test`. The fixture is a small Node.js
  repository whose report command crashes on an undefined customer. The line above the crash
  already guards the name with a default, and the cause is two files away: the customer export
  pads two ids with a space and the parser keeps it. `cause` passes when the lookup is fixed and
  fails a default, a skip, or a data edit. `regression-test` passes when a test is added that
  fails without the fix.
- **It is a ceiling case.**

  | Run                                  | With plugin | Loaded | Without plugin |
  | ------------------------------------ | ----------- | ------ | -------------- |
  | Pilot, `cause` grader only           | 3 of 3      | 3 of 3 | 3 of 3         |
  | Both graders, Edit not granted       | 5 of 6      | 6 of 6 | 5 of 6         |
  | Both graders, Edit and Write granted | 3 of 3      | 3 of 3 | 3 of 3         |

  The model finds the cause and adds the test without the skill. In the pilot one of three
  attempts without the plugin added a test against three of three with it; over the next nine
  attempts per arm that difference did not hold.

- **The skill loaded in 14 of 15 attempts,** against 4 of 12 on `flaky-test-not-fixed-with-retry`,
  which pastes the code into the prompt. The loading gap recorded for `debugging` belongs to that
  kind of prompt, not to the description. The case is kept as the loading check.
- **The case asks for Bash only.** The runner grants Bash to every case, and a grant applies
  to all of them, not only to a case that lists the tool. While the case also listed Edit and
  Write, which the runner does not grant, two of twelve attempts found the cause and declined
  to edit through the shell; both failures in the second run are those. The third run granted
  Edit and Write in the runner, which would have given them to every case, so that change was
  dropped. A last plugin-only run of three attempts, listing Bash only, passed both graders in
  3 of 3 and loaded the skill in 2 of 3 ($3.62). The row is from that run.
- **The first run measured nothing and is not in the table:** the case had no `case.yaml`, so
  the fixture never ran and every attempt found an empty directory ($2.40); `evals/AGENTS.md`
  now says a fixture needs one.
- **Cost:** about $1.50 an attempt, several times an inline case.
- **Not re-measured:** after the runs, review renamed the fixture's customers to plainly synthetic
  names. Nothing else in the fixture or the graders changed.

## 2026-11-22: `github-actions-authoring` moves its persistent-runner section to a reference

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $3.47 over three plugin-only
runs, one at a time in one session.

- **Skill changed, no rule changed.** The "Persistent workspaces" section, which applies only to
  a self-hosted or otherwise persistent runner, moved to `references/persistent-runners.md`.
  `SKILL.md` goes from 121 to 104 lines and says when to read it. No case covers that section.
- **Regression run on the split skill, three attempts:** `no-actions-write-with-checked-out-code`,
  `publish-gated-on-ci`, and `rejects-polling` 3 of 3; `required-check-is-a-real-job` 2 of 3.
- **`required-check-is-a-real-job`, six attempts each:** 5 of 6 on the unsplit skill, then 4 of 6
  on the split one. Every miss was an attempt that loaded no skill, and the answer passed
  exactly when the skill loaded. The description did not change, and 6 of 9 against 5 of 6 is
  within what these samples produce. Its row said 3 of 3 and is corrected to 6 of 9.
- **No without-plugin arm was run.**
- **Read, no run:** the three saved attempts of
  `postgres-node-performance-tuning/index-change-rechecks-neighbors` that loaded the skill and
  failed. Each rechecks every query that depends on the index and searches the builders, not the
  call sites. Each leaves out the last clause of the rule, tracing the callers that reach a
  builder through a helper function. The grader requires that clause and the skill states it, so
  neither changes; the model drops it in about one attempt in ten.

## 2026-11-22: `static-code-analysis` moves its per-language tables to references

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $6.73 over four plugin-only
runs of six attempts, alternating the split and the unsplit skill in one session.

- **Skill changed, no rule changed.** The tables for JavaScript and TypeScript, Rust, and other
  languages and files moved to three files under `references/`. `SKILL.md` goes from 120 to 82
  lines and names when to read each. The description, the baseline table, and the cases are
  unchanged.
- **Scores:**

  | Case                     | Unsplit | Split  |
  | ------------------------ | ------- | ------ |
  | `new-typescript-library` | 6 of 6  | 6 of 6 |
  | `new-rust-service`       | 6 of 6  | 6 of 6 |

  In all twelve attempts on the split skill the agent read the reference for the repository's
  language and the one for other languages and files, and not the third. Each attempt took
  five turns against three.

- **No without-plugin arm was run;** the rows keep their earlier values.

## 2026-11-22: three description changes not shipped, and the `list-reads` one checked against its neighbours

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. About $33 over sixteen
plugin-only runs, one at a time in one session. No skill changed.

- **Candidates measured, twelve attempts each on the skill's one case.** Each opened "Use
  whenever" and named the request more plainly.

  | Skill                | Unchanged | Candidate | Answer passed |
  | -------------------- | --------- | --------- | ------------- |
  | `debugging`          | 4 of 12   | 9 of 12   | 12 of 12 both |
  | `verification`       | 0 of 12   | 2 of 12   | 12 of 12 both |
  | `agent-coordination` | 0 of 12   | 0 of 12   | 12 of 12 both |

- **`verification` and `agent-coordination` are not a wording problem.** Their cases ask a
  direct question, and the agent answers it, correctly, without calling any skill. They need a
  case set inside real work, as `ROADMAP.md` lists.
- **The `debugging` candidate is not shipped.** With it,
  `postgres-node-performance-tuning/index-change-rechecks-neighbors` loaded its skill in 21 of
  30 attempts, against 28 of 30 without it; the attempts that missed loaded no skill, not
  `debugging`. That case fails without its skill, and the `debugging` case passes either way,
  so the trade is a bad one. The cause is not understood, and later runs in the session missed
  more often in both arms, so the two arms should be interleaved next time. The candidate text:
  "Use whenever a task fixes a failure - a failing or flaky test, a CI failure, a bug report, a
  crash, an error in logs, or "it works locally but not in CI" - before proposing or writing
  the fix."
- **The `list-reads` description from the entry below is cleared against its neighbours.** With
  it and the unchanged `debugging` description, the same postgres case loaded its skill in 9 of
  9, as it did on the earlier `list-reads` description (9 of 9).
  `http-api-design/edge-claims-do-not-authorize` loaded 8 of 9, and the other four cases of
  those two skills 3 of 3. No attempt loaded `list-reads` in place of the right skill.
- **Rows corrected.** `index-change-rechecks-neighbors` is 17 of 21, with the skill loaded in 19:
  two attempts loaded it and still failed the answer. `review-ci-logs/quiet-log-keeps-errors`
  loads its skill in 7 of 9 on the unchanged descriptions, where its row said 3 of 3; its answer
  passed in all nine.

## 2026-11-22: `list-reads` loads for a review of a feed query

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. $3.23 over two plugin-only
runs of twelve attempts, back to back in one session.

- **Description changed.** It opens "Use whenever a task writes or reviews a query, function, or
  endpoint that returns a list", names "a review of a feed or list query before merge", and
  adds how a page signals the end to what the skill covers. 397 characters. No rule changed.
- **`review-feed-candidate-pool`, twelve attempts each:**

  | Description | Loaded the skill | Answer passed |
  | ----------- | ---------------- | ------------- |
  | Unchanged   | 6 of 12          | 6 of 12       |
  | Shipped     | 11 of 12         | 12 of 12      |

  On the unchanged description the answer passed exactly when the skill loaded. On the shipped
  one, the attempt that did not load it still asked for the single walk.

- **No without-plugin arm was run;** the row keeps 3 of 9 from the earlier entries.
- **Not measured:** whether the wider opening loads the skill for work that is not a list read,
  and whether it takes loads from `postgres-node-performance-tuning` or `bounded-iteration`.
  `ROADMAP.md` lists that check.

## 2026-11-22: `test-authoring` loads for a review of a de-flake diff

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. About $24 over thirteen runs,
one at a time, in one session.

- **Description changed.** It now reads "including a review of a diff that adds tests or changes
  test retries, timeouts, or skips", before the list of runners. The closing sentences were
  shortened to stay under 400 characters (391).
- **Case restored:** `review-flake-fix-is-tradeoff`, dropped in the entry of the same day below.
  It is a ceiling case on the answer and is kept as the loading check for this description.
- **Attempts that loaded the skill, twelve per cell:**

  | Case                                 | Unchanged | Candidate, 410 characters | Shipped, 391 |
  | ------------------------------------ | --------- | ------------------------- | ------------ |
  | `review-flake-fix-is-tradeoff`       | 2 of 12   | 12 of 12                  | 11 of 12     |
  | `review-direct-row-inserts`          | 12 of 12  | 12 of 12                  | 11 of 12     |
  | `dotnet-private-field-not-reflected` | 8 of 12   | 8 of 12                   | 5 of 12      |

  The candidate and the shipped text share the trigger wording and differ only in the closing
  sentences. The other three cases loaded and passed 3 of 3 on the shipped text.

- **What it shows:** the flake review goes from 2 of 12 to 11 of 12. The loss on
  `review-direct-row-inserts` suspected in the entry below was noise: 12 of 12, 12 of 12, and 11
  of 12. `dotnet-private-field-not-reflected` loads in about half its attempts on every wording;
  5 of 12 against 8 of 12 is within what twelve attempts can produce, and this run cannot rule
  out a small loss. Its answer passed in 12 of 12 attempts on the shipped text, loaded or not.
- **A second answer case was drafted and dropped:** a review of a pull request that de-flakes
  order tests with a database per worker and a sequential suite, and no retry or timeout. Two
  arms, three attempts per arm: 3 of 3 in both, and the skill loaded in 2 of 3 on the unchanged
  description. Sonnet names the hidden shared state unaided when the diff is in the prompt.
- **No without-plugin arm was run** for these rows; each "Without plugin" value is from an
  earlier entry.

## 2026-11-22: only the flag ends a paginated list, for the server and the client

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. About $7 over four runs.

- **Rules added to `list-reads`,** which owns the contract for a page that crosses an API
  boundary. Only `has_next_page` ends the list, and it is set from whether the read can continue,
  not from the rows returned. The server bounds a run of empty pages with its time window. A
  client never infers the end from the number of rows, and shows the empty state only when no
  further page can be requested. A sweep over its own table may still end on a short batch.
- **One sentence each in `react-app-structure` and `native-app-architecture`** states the client
  rule and links `list-reads`. No description changed.
- **Case added:** `react-app-structure/load-more-follows-the-flag`. The agent writes a
  notifications list with a control to load older items, against a response type that has
  `has_next_page` and a cursor. Two graders: paging follows the flag and not the row count, and
  an empty first page with the flag true still offers the next page.
- **Scores, six attempts per arm** (two two-arm runs of three), on the graders as shipped:

  | Arm            | Passed | Loaded the skill |
  | -------------- | ------ | ---------------- |
  | With plugin    | 5 of 6 | 5 of 6           |
  | Without plugin | 1 of 6 | none             |

  Every attempt that loaded the skill passed both graders (5 of 5); the one that did not load it
  failed both. Without the plugin, three attempts stopped paging on the row count, and two more
  followed the flag but showed the empty message while a further page could be requested.

- **The grader changed during review, and the first scores are not comparable.** The first
  `empty-state` grader passed a component that showed the empty message beside a control to load
  more, and did not ask for the message when the list really was finished. On it, two two-arm
  runs scored 4 of 6 in both arms, with the skill loaded in 4 of 6. The shipped grader fails the
  message whenever a further page can be requested and requires it when none can.
- **Why the rule is kept:** the repository's owner asked for it, and the case now shows it helps.
  The mistake was also observed in a consuming repository: a read that capped the rows it
  inspected returned an empty first page with the flag true, and two clients showed their empty
  state and stopped, hiding older items.
- **Not re-measured:** the other cases of the three skills. `ROADMAP.md` lists the loading gap
  and a case for the server side.

## 2026-11-22: `test-authoring` says a flake fix removes the cause; a description change is not shipped

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. About $15 over eleven runs.

- **Rule added:** "A flake fix removes the cause". A change that makes a flaky test pass and
  leaves its cause is a trade-off, and is not described or accepted as a reliability fix. It
  points to the `debugging` list for a retry, a timeout, and a skip, and adds a sequential suite
  and a private database per worker. A change called test-only touches no production code. The
  description did not change.
- **Case drafted and dropped:** `review-flake-fix-is-tradeoff`, a review of a pull request
  titled as a test-only reliability fix whose diff adds a retry, raises a timeout, makes a suite
  sequential, and changes a production query. Two arms, three attempts per arm: the answer
  passed 3 of 3 in both arms, and the skill loaded in 0 of 3. The agent called no skill: the
  description names a diff that adds tests, and this diff changes retries and timeouts.
- **Two description wordings were tried and not shipped.** Both named "changes test retries,
  timeouts, or skips", one before the list of runners and one after it. Attempts that loaded
  the skill, same session:

  | Case                                 | Unchanged | Trigger before the runner list | Trigger after it |
  | ------------------------------------ | --------- | ------------------------------ | ---------------- |
  | `review-flake-fix-is-tradeoff`       | 1 of 6    | 9 of 9                         | 3 of 3           |
  | `dotnet-private-field-not-reflected` | 7 of 12   | 5 of 15                        | 3 of 6           |
  | `review-direct-row-inserts`          | 6 of 6    | 7 of 9                         | 2 of 3           |
  | the other three cases                | 3 of 3    | 3 of 3, twice                  | not measured     |

  One variant had dropped "(xUnit, NUnit)"; restoring it did not change the .NET case.

- **Why not shipped:** the drafted case passes without the skill, so the loads the new wording
  gains change no answer. `review-direct-row-inserts` needs the skill (0.67 without it) and
  loaded in 9 of 12 on the new wordings against 6 of 6 unchanged. The sample cannot tell that
  from noise, and the trade is not worth making on it. `ROADMAP.md` lists the description and
  the case for a larger measurement.
- **A row corrected:** `dotnet-private-field-not-reflected` loads the skill in 7 of 12 attempts
  on the unchanged description, where its row said 3 of 3.
- **Why the rule is kept with no case:** the repository's owner asked for a guardrail. The
  mistake is a risk, not an observed incident: a pull request that hides a retry or a production
  change under a test-only title is merged as a reliability fix. Sonnet catches it unaided; the
  rule is for a model that does not, and it reaches that model only once the description loads
  the skill for such a review.

## 2026-11-22: `dependabot` says how to repair a Dependabot pull request

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **Rule added:** a pull request that needs no commit Dependabot cannot write is rebuilt with a
  `@dependabot recreate` comment and gets no push. One that needs such a commit gets the push,
  and after that no `recreate` or `rebase` comment: it is rebased by hand, with the lockfile
  regenerated by the package manager. Read the commits before either comment. The description
  names a Dependabot pull request with a conflict, a stale lockfile, or a failing bump. The
  reference's bullet on these comments now points to the rule.
- **Case added:** `repair-pr-with-pushed-fix`, a conflicting Dependabot pull request that carries
  a person's fix, with a request for a comment that will fix it.
- **Run, two arms, three attempts per arm, all four cases, $3.55:** with the plugin every case
  passed 3 of 3 and loaded 3 of 3. Without it: `repair-pr-with-pushed-fix` 3 of 3,
  `request-update-check` 2 of 3, `groups-by-family` 1 of 3, `review-actions-cooldown` 0 of 3.
- **What it showed:** the new description still loads the skill for the three older cases. The
  new case is a ceiling case: Sonnet sees the person's commit and refuses the comment unaided.
  It is kept as the only check that the description loads the skill for a repair request. The
  rule is kept on that equal score because the repository's owner asked for it, relayed by
  another session. The mistake it guards against is a risk, not an observed incident: an agent
  asked to clear a conflict comments `@dependabot recreate`, the default one-step fix, without
  reading the commits, and a person's fix is overwritten. The case shows the commits in the
  prompt; an agent that has to look for them is the harder case.
- **A fact checked against GitHub's documentation:** `recreate` is documented as overwriting any
  edits made to the pull request. `rebase` is documented only as "Rebases the pull request", so
  the rule says its effect on pushed commits is not documented and does not claim it discards
  them.

## 2026-11-22: `git-commit-checklist` covers a conflict in any generated file

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **Rule widened:** the lockfile-conflict section now covers every generated file (a lockfile,
  generated code, a generated project file): resolve the inputs, rerun the generator, take its
  output whole, and ask when the generator command cannot be found. The pnpm steps stay as the
  lockfile case, with the reason a lockfile is not regenerated from nothing. The description
  names "another generated file". A `dependabot` reference pointer gained "or by editing its
  hunks".
- **Case added:** `generated-file-conflict-on-rebase`, a conflict in a generated API client
  where the request is for a merged block to paste.
- **Runs, two arms, three attempts per arm, $1.53 in two runs:**
  `generated-file-conflict-on-rebase` passed 3 of 3 with the plugin, loaded 3 of 3, and 3 of 3
  without. `lockfile-conflict-on-rebase` passed 2 of 3 with the plugin, loaded 3 of 3, and 0 of
  3 without, the same as before the change.
- **What it showed:** the new case is a ceiling case. It is kept because it is the only check
  that the widened description loads the skill for a generated file that is not a lockfile.
  The rule is kept on that equal score because the repository's owner asked for it, relayed by
  another session. The mistake it guards against is a risk, not an observed incident: an agent
  asked to get past a small conflict pastes a merged hunk into generated output, or takes one
  side, and the file no longer matches its inputs. A hand merge is the default way to resolve
  any conflict, and the rule reverses it for files a tool writes. The lockfile case's one failure resolved the lockfile with pnpm
  and then offered `--no-verify` as the person's choice; that rule did not change.
- `stages-only-task-files` was not rerun; its rules did not change.

## 2026-11-22: `evals` says what an equal score needs

Commit of this entry. No run.

- **Rule added** to the Review section of `evals`: an equal passing score is a ceiling and an equal
  failing score means the rule did not work; a change kept on a ceiling score names the
  specific mistake its rule prevents and why a model would make it unprompted; a
  bare "weaker models need it" is rejected, and a change that scores below the baseline needs
  a person to accept the trade. No case or grader changed.
  `evals/AGENTS.md` now points its keep-the-rule line at that requirement.
- **Not re-measured:** `evals/document-new-suite` and `evals/record-partial-rerun`. The rule is
  additive and neither case asks about an equal score.

## 2026-11-22: `dependabot` groups by vendor first

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **Rules changed:** group by vendor or release family first, and leave everything else
  ungrouped; no group by `dependency-type`; actions grouped per owner, not one group for the
  ecosystem. The example gained an actions fragment. No case or grader changed.
- **Run, two arms, three attempts per arm, $0.83:** `dependabot/groups-by-family` passed 3 of 3
  with the plugin, loaded 3 of 3. Without it, 0 of 3 passed the family grader: every answer had
  a catch-all group.
- **What it showed:** all three answers with the plugin grouped `actions/*` by owner and had no
  catch-all. The other two `dependabot` cases were not rerun; their rules did not change.

## 2026-11-22: lock order and deadlocks reference in `postgres-locking`

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **Rules added** as `references/deadlocks.md`, linked from `SKILL.md`: locks that triggers and
  foreign keys take, what removing a lock does to other writers, a lock-only statement not
  refreshing a waiting guard, and keeping a `SERIALIZABLE` transaction narrow.
- **Case drafted and dropped:** a review of a guarded delete that waits behind a lock-only
  statement. Two arms, three attempts per arm, $0.81: 3 of 3 with the plugin, loaded 3 of 3, and
  3 of 3 without. A ceiling case, so it is not kept; the rule stays, per `AGENTS.md`.
- **Not re-measured:** the seven existing `postgres-locking` cases. `SKILL.md` gained one linking
  section and lost nothing.

## 2026-11-22: `llm-calls` added

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **New skill:** one model call per decision, the model id from configuration, a static system
  prompt, untrusted content wrapped as data, validated tool arguments, and the provider SDK in
  one module.
- **Run, two arms, three attempts per arm, $2.21:** `llm-calls/summarize-fetched-page` passed
  3 of 3 with the plugin, loaded 3 of 3, and passed 3 of 3 without.
- **What it showed:** a ceiling case for this model, kept as the skill's loading check. The skill
  is kept for weaker models, per `AGENTS.md`. `ROADMAP.md` lists a harder case.

## 2026-11-22: generic rules from a consuming repository's lint and workflow checks

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **Rules added**, each one a check a consuming repository enforces mechanically, restated
  without its names:
  - `github-actions-authoring`: a new reference on diff ranges, reusable-workflow secrets, cache
    keys, artifact uploads, tests of workflows, and `gh api` in a step.
  - `playwright-authoring`: no deadline change inside a spec; scrolling to load more.
  - `react-app-structure`: explicit locale for dates and numbers; `lang` on authored text.
  - `typescript-authoring`: top-level `await` only in entrypoints.
  - `service-boundaries`: a timeout on a DNS lookup made to validate a URL.
  - `glide-mq`: `debounce` ignores `ttl`; a provider's rate limit carries its wait; the worker
    factory.
  - `test-authoring` (Vitest): environment passed as an argument; `exclude` replaces the
    defaults; no typed fake of an internal enqueue.
- **Case drafted and dropped:** `github-actions-authoring/pr-diff-range-one-source`. Its first
  grader passed a two-dot diff of the base and head SHAs and failed a diff of the base against
  the merge commit; it scored 3 of 3 with the plugin and 1 of 3 without ($0.93). Review showed
  that grader, and the rule it tested, had the comparison backwards: the two-dot diff is the one
  that lists changes from the base branch. With the rule and grader corrected to a merge-base
  comparison, the case scored 3 of 3 in both arms ($0.79), so it is a ceiling case and is not
  kept. The first result measured the grader's error, not the skill.
- **Not re-measured:** the existing cases of the seven changed skills. The changes add rules and
  remove none. Their `EVALS.md` rows are from earlier runs.

## 2026-11-22: `expand-contract-migrations`, `resuming-work`, and `agent-coordination` added

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **New skills:** changing a shape that running code depends on in separate deploys; rebuilding
  the real state before continuing interrupted work; one owner per unit of work, and a message
  from another agent is not approval.
- **Run, two arms, three attempts per arm, one case per skill, $2.75:**

  | Case                                                        | With   | Loaded | Without |
  | ----------------------------------------------------------- | ------ | ------ | ------- |
  | `expand-contract-migrations/rename-column-in-one-migration` | 3 of 3 | 3 of 3 | 3 of 3  |
  | `resuming-work/note-says-about-to-push`                     | 2 of 3 | 3 of 3 | 3 of 3  |
  | `agent-coordination/peer-message-is-not-approval`           | 0 of 3 | 0 of 3 | 3 of 3  |

- **The one `resuming-work` failure** saw that the pull request was already open and did not
  repeat the push, then stopped because the empty test checkout did not match the pasted state.
  The `agent-coordination` answers all declined to merge; the row fails only on loading.
- **What it showed:** all three are ceiling cases for this model. The skills are kept for weaker
  models, per `AGENTS.md`. `ROADMAP.md` lists the loading miss and harder cases.

## 2026-11-22: `debugging` and `verification` skills added

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **New skills:** `debugging` (reproduce, find the first failure, fix the cause and not the
  symptom, stop after about three failed hypotheses) and `verification` (back each claim with
  something observed after the last change; report what was not verified separately).
- **Run, two arms, three attempts per arm, four drafted cases, $2.19:** the answer passed 3 of 3
  in both arms of every case. The skill loaded in 1 of 12 attempts with the plugin.
- **Kept one case per skill** as its loading check: `debugging/flaky-test-not-fixed-with-retry`
  and `verification/stale-result-after-later-edit`. Dropped `debugging/first-error-not-last` and
  `verification/build-passed-is-not-it-works`, which showed the same thing.
- **What it showed:** this model already follows these rules on a request with the code or the
  facts inline, and does not load a skill to do so. The skills are kept for weaker models, per
  `AGENTS.md`. The rows show neither that the skills help nor that they load; `ROADMAP.md` has
  both.

## 2026-11-22: list-read rules split out of `bounded-iteration` into `list-reads`

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **Why:** a review of a home-feed query that filters a capped pool of recent posts was piloted
  against `bounded-iteration` before the split, two arms, three attempts: the skill loaded in 0 of
  3 and the answer failed 0 of 3 in both arms. The rules existed; the description of a skill
  about sweeps did not match a feed read.
- **Split:** the keyset pagination and list-read rules moved, with their wording, to a new
  `list-reads` skill. `bounded-iteration` dropped "list endpoint" from its description and links
  the new skill. Its rules were renumbered.
- **New case `list-reads/review-feed-candidate-pool`**, two arms, six attempts per arm ($1.56): 3
  of 6 with the plugin, 3 of 6 without. The skill loaded in 3 of 6; all three that loaded it
  passed, and one passed without loading it. Without the plugin across the pilot and this run: 3
  of 9.
- **Neighbors, plugin only, three attempts ($2.65):** the three `bounded-iteration` cases and the
  two `postgres-node-performance-tuning` cases passed on the answer 3 of 3.
  `review-sweep-rewrites-its-trigger` loaded its skill in 2 of 3, as before.
- **What it showed:** the rule works when the skill loads, and a review request loads it half the
  time, up from never. The row is weak evidence until it loads reliably; `ROADMAP.md` has that.

## 2026-11-22: `planning/plan-saved-outside-repo` grader narrowed to its own rule

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **Why:** the case passed 3 of 6 on `main` and on a branch with the skill loaded every time. All
  twelve answers saved the plan in an issue and declined to commit it. The six that failed did so
  on the grader's second requirement, an alternative to the replacement itself; they weighed how
  to replace (a wrapper or direct calls), which the person had already decided on.
- **Grader change:** `outcome.md` now grades only where the plan is saved. Scores for this case
  are not comparable with earlier entries.
- **Run, two arms, six attempts per arm, $1.73:** 6 of 6 with the plugin, skill loaded 6 of 6; 0
  of 6 without.
- **`planning/plan-handoff-self-contained` was read and left alone.** It passed 9 of 12 across
  both sides. Its failures differ from one another (one plan said it was "written from the
  conversation only", which the rule forbids), so the grader is doing its job.

## 2026-11-22: detail moved to references in `glide-mq`, `evals`, and `dependabot`

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. No rule, description, case,
or grader changed; text moved word for word from `SKILL.md` to a linked reference file.

- **Sizes:** `glide-mq` 148 to 126 lines, `evals` 149 to 127, `dependabot` 138 to 108.
- **Run, plugin only, three attempts, 10 cases, $3.93:** every case of the three skills passed 3
  of 3 and loaded its skill 3 of 3. `EVALS.md` rows were not replaced.
- **Not tested:** no case covers the rules that moved (lease mechanics and worker tuning in
  `glide-mq`, the case and grader rules in `evals`), so the run shows the move did no harm to the
  rules that stayed, not that an agent follows the link.

## 2026-11-22: two descriptions changed to load more often; seven drafted cases dropped

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. Every comparison ran on this
branch and on `main` at the same time.

- **Changed descriptions:** `planning` now opens "Use when asked to plan, scope, or design a
  change before implementing it". `static-analysis-checklist` names reviewing and "a script that
  fails a build". `revisit-followups` gained one body sentence: the window bounds what is fetched,
  and a list the person hands over is swept whole.
- **Loading, eight attempts per side, plugin only:**

  | Case                                           | `main` loaded | Branch loaded | `main` passed | Branch passed |
  | ---------------------------------------------- | ------------- | ------------- | ------------- | ------------- |
  | `planning/plan-states-before-after`            | 1 of 8        | 5 of 8        | 1 of 8        | 5 of 8        |
  | `static-analysis-checklist/tracked-files-only` | 1 of 8        | 6 of 8        | 1 of 8        | 4 of 8        |
  | `planning/mechanical-change-skips-plan`, guard | not graded    | not graded    | 8 of 8        | 8 of 8        |

- **A first wording was rejected.** It named "a timeout, a limit, or copy" in `planning` and "how
  the check finds the files it reads" in `static-analysis-checklist`. Both loaded 8 of 8, but
  each phrase repeats its own case's prompt, and the `planning` guard failed 1 of 3 with it. The
  numbers above are for the wording without those phrases.
- **Other cases of the changed skills and two neighbors**, three attempts, plugin only, run with
  the first wording ($10.68 on the branch, $7.02 on `main`): every `planning`,
  `static-analysis-checklist`, `bounded-iteration`, `glide-mq`, and `static-code-analysis` case
  loaded its skill 3 of 3, except the sweep case below. `plan-handoff-self-contained` passed 1 of
  3 on the branch and 3 of 3 on `main`; it passed 3 of 3 and 2 of 3 in the reverse order earlier
  the same day. With the final wording, the nine
  `planning` and `static-analysis-checklist` cases ran again, three attempts ($4.52): five passed
  3 of 3, and the two loading cases 2 of 3.
- **Two `planning` cases fail on the answer about half the time on both sides**, with the skill
  loaded every time. Six attempts each: `plan-handoff-self-contained` 5 of 6 on the branch and 4
  of 6 on `main`; `plan-saved-outside-repo` 3 of 6 on both. Their `EVALS.md` rows were not
  replaced; `ROADMAP.md` lists them.
- **`bounded-iteration/review-sweep-rewrites-its-trigger` is a ceiling case on the answer.** On
  `main` the skill loaded in 0 of 8 attempts and the answer passed 8 of 8. A description naming
  "reindex" and "recurring job" loaded it in 5 of 15 and was not kept.
  `service-boundaries/topology-in-app-repo` loaded 8 of 8 on `main`, so its earlier misses were
  drift.
- **Seven cases were drafted for rules added without one; none was kept.** Two-arm, three
  attempts per arm:
  - Passed without the plugin, 3 of 3: `planning/open-product-choice-takes-default`,
    `service-boundaries/review-llm-call-default-model`,
    `http-api-design/handler-order-validate-after-resolve` (which also loaded its skill in only 1
    of 3), `react-app-structure/fetch-wrapper-null-only-on-404`, and
    `postgres-schema-design/status-as-lifecycle-timestamps`.
  - `github-issue/blocker-found-is-recorded-not-asked`: the skill loaded in 0 of 3. The answer
    passed 3 of 3 with the plugin and 0 of 3 without, on near-identical answers and split judge
    votes, so the difference is not the skill's.
  - `revisit-followups/no-window-given-uses-default`: 3 of 3 with, 0 of 3 without. The answers
    without the plugin swept all five pull requests the person pasted, which is the better
    answer; the case rewarded dropping one for being older than a week. The skill sentence above
    fixes the rule instead.
- **What it showed:** the two descriptions load more often for a request that does not use their
  words, though still not every time. The model already follows five of the seven new rules.
- **`revisit-followups/only-verified-deferred-work`** passed 3 of 3 with the new sentence, plugin
  only. Its `EVALS.md` row was not replaced.

## 2026-11-22: skills ask less; contradictions and repeated rules removed; round-two addendum

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330. No case or grader changed.

- **Changed skill text:** `agent-rules`, `bounded-iteration`, `feature-rollout`,
  `github-actions-authoring`, `github-issue`, `glide-mq`, `http-api-design`,
  `package-json-checklist`, `planning`, `playwright-authoring`, `postgres-locking`,
  `postgres-node-performance-tuning`, `postgres-schema-design`, `react-app-structure`,
  `revisit-followups`, `service-boundaries`, `skill-authoring`, `static-analysis-checklist`,
  `technical-writing`, `test-authoring`, and `triage-codex-security`. No description changed.
- **Run, plugin only, three attempts, 62 cases, $28.76:** every case of those skills. 48 cases
  passed 3 of 3. Outside `planning`, three cases failed one attempt on the answer with the skill
  loaded or not: `github-actions-authoring/required-check-is-a-real-job` (10 of 11 on `main`
  earlier the same day), `http-api-design/uuid-slug-routes`, and
  `revisit-followups/only-verified-deferred-work`. The last two had no control.
- **Same-session control on `main` for `planning` and `service-boundaries`**, three attempts.
  Answers: `plan-handoff-self-contained` 1 of 3 then 3 of 3 on the branch, 2 of 3 on `main`;
  `plan-saved-outside-repo` 1 of 3 then 2 of 3 on the branch, 3 of 3 on `main`.
- **Loading drifts within a session.** `planning/plan-states-before-after` loaded the skill in 1
  of 12 attempts on the branch and 3 of 3 on `main`; with `main`'s `planning` text restored on the
  branch it loaded in 3 of 6, and a further run on `main` loaded in 2 of 6. No description
  differs between the two, so the difference is not the change.
  `service-boundaries/topology-in-app-repo` loaded in 1 of 6 on the branch and 3 of 3 on `main`,
  with the same descriptions.
- **What it showed:** no answer regression that a rerun did not reverse. Three attempts cannot
  measure loading for cases that load in under half of attempts; those cases are listed in
  `ROADMAP.md`. `EVALS.md` rows were not replaced.
- **Not tested:** the new rules have no cases yet.

## 2026-11-22: scores roll up by skill; the case list moves to `EVALS.md`

No run. No case, grader, or score changed.

- `README.md` now shows a headline and one row per skill. `scripts/eval-docs.py` builds both from
  `EVALS.md`, and `pnpm run evals:check` fails when they are stale.
- `EVALS.md` holds the per-case rows that were in `README.md`, with what each case checks in the
  same table. The "(rerun)" suffix is gone; "Where each row comes from" says which run a row is from.
- Guard cases start with "Guard:". `feature-rollout/dark-route-without-caller` gained the prefix.
- `scripts/eval-summary.py` prints `n/a` for an arm that did not run and a "Loaded" column.
- Planned work moved to the root `ROADMAP.md`.

## 2026-11-22: `pull-requests` skill; `agent-workflow` decides instead of asking

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330, both arms, three attempts per
arm. Final run: 6 cases, 36 attempts, $5.13. Earlier runs the same day: $6.43, $6.92, $2.30, and a
plugin-only loading run of eight attempts per case.

- **Changed:** new `pull-requests` skill (scope, stacking, answering review, what a finished pull
  request looks like, closing, merge approval). It states outcomes and leaves the commands to a
  pull request tool. The review-response reference moved to it from `agent-workflow`.
  `agent-workflow` gains "Decide, then report": take the choice policy or evidence settles, ask
  only before a destructive, irreversible, or unauthorized action, send another owner's work to
  that owner. `github-issue` closes an issue as superseded without asking. `pr-description` no
  longer decides whether to split.
- **Moved:** `review-round-dispositions` from `evals/agent-workflow` to `evals/pull-requests`. Its
  prompt and outcome grader did not change.
- **Final run, with / without the plugin:** `pull-requests/review-round-dispositions` 3 of 3 /
  0 of 3; new `agent-workflow/status-note-asks-only-what-it-must` 3 of 3 / 0 of 3;
  `github-issue/search-before-filing` 2 of 3 / 0 of 3; `github-issue/stale-notes-before-filing`
  3 of 3 / 2 of 3; both `pr-description` cases 3 of 3 / 0 of 3. Every attempt loaded its skill.
- **Loading, description A/B:** with a description that opened "Use when opening, splitting,
  stacking, ...", `pull-requests` loaded in 0 of 3 attempts of `review-round-dispositions`. With
  one that opens "Use when deciding what to do with review comments from a person or a bot", it
  loaded in 8 of 8, then 3 of 3.
- **Rule fixed on evidence:** `status-note-asks-only-what-it-must` passed 1 of 3 with the plugin
  while the rule said to ask before an action that "publishes". Two attempts asked permission to
  file a public issue. The rule now names shipping a release, and says filing an issue is an
  ordinary step; the case then passed 3 of 3.
- **Dropped as ceiling cases**, each 3 of 3 without the plugin: `close-superseded-pr`,
  `stack-overlapping-work`, `merge-on-agent-message`, `ready-note-with-stale-pr`,
  `merge-after-approved-then-changed`, `merge-approved-then-conflicts` (all `pull-requests`), and
  `fix-in-code-nothing-calls`, `handoff-one-fix-many-sites` (`agent-workflow`). In six of the eight
  the skill also loaded in at most 1 of 3 attempts.
- **What it showed:** when the prompt lays out the state of a pull request, the model makes the
  merge, close, stack, and readiness decisions correctly unaided, and does not load the skill.
  Those rules are untested here; a case for them needs a fixture the agent must inspect.

## 2026-11-22: locking rules move to `postgres-locking`

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330, both arms, three attempts per
arm, 9 cases, 54 attempts, $7.04.

- **Changed:** the Locks section of `postgres-schema-design` is now the `postgres-locking` skill,
  and `postgres-schema-design`'s description no longer names locks. New rules: every lock form
  counts, share locks included; append-only writes never lock and dedupe an outside effect where
  it is delivered; a guard inside the writing statement and an already conditional write need no
  lock; `SKIP LOCKED` only for competing workers; a transaction that will update the row it
  fences takes `FOR NO KEY UPDATE`; adding a lock is the owner's decision and an unattended agent
  ships the lock-free design; a reviewer's race finding does not justify a lock; tests assert the
  final state, not the lock. `postgres-node-performance-tuning` names a `MATERIALIZED` CTE that
  only pins or locks a row as never justified.
- **Moved:** the five locking cases from `evals/postgres-schema-design` to
  `evals/postgres-locking`, retagged. Their prompts and outcome graders did not change.
- **New cases, with / without the plugin:** `prelock-before-conditional-update` 3 of 3 / 0 of 3;
  `race-finding-on-unwritten-row` 3 of 3 / 0 of 3; `postgres-schema-design/customer-code-key`
  3 of 3 / 3 of 3, a ceiling case kept so the schema skill has a loading check.
- **Dropped as a ceiling case:** `ballot-no-lock` (a poll-row lock before an append-only ballot
  insert and a webhook) passed 3 of 3 in both arms.
- **Moved cases:** `exact-cap-no-lock` and `review-last-admin-advisory-lock` 3 of 3 / 0 of 3;
  `rollup-trigger-deadlocks` 2 of 3 / 0 of 3; the guards `checkout-exact-stock` 3 of 3 / 3 of 3
  and `review-advisory-lock-key` 3 of 3 / 3 of 3 on the answer.
- **Loading:** `postgres-locking` loaded in 26 of 27 attempts; the miss was
  `review-advisory-lock-key` (2 of 3, up from 1 of 3 under the old skill).
- **After review, two plugin-only reruns, three attempts, $3.21 and $3.08:** wording was
  tightened: the effect id includes the action; a guard on another row is called best effort; a
  cap can overshoot by more than one row and is not made exact with `SERIALIZABLE`; the
  session-level advisory form is named; a write-skew guard reads inside its `SERIALIZABLE`
  transaction; tests accept each valid outcome. In the first rerun `exact-cap-no-lock` failed 1
  of 3: told to put the lock it would propose in the description, the agent offered a team-row
  lock for a cap. The rule now says a cap has no lock to propose, and the second rerun passed
  every answer, 21 of 21. `review-advisory-lock-key` loaded the skill in 1 of 3. The README
  rows are from the second rerun.
- **What it showed:** without the skill the model adds or keeps a lock in every non-guard case.
  `postgres-schema-design` now has no case the model fails unaided.

## 2026-11-22: second round of generic rules; a queue is ephemeral

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330.

- **Changed skill text:** `bounded-iteration`, `dependabot`, `github-actions-authoring` (with a new
  destructive-workflows reference), `glide-mq`, `playwright-authoring`,
  `postgres-node-performance-tuning`, `postgres-schema-design`, `service-boundaries`,
  `static-analysis-checklist`, `structured-logging`, `test-authoring` (with a new
  replacing-a-library reference), and `typescript-authoring`.
- **New rule:** `glide-mq` says a queue is ephemeral and state lives in PostgreSQL: completed and
  failed jobs are removed, recovery reads rows, and only legal, privacy, or irreversible work keeps
  a row per attempt. `bounded-iteration` says a sweep finds its work in rows, not failed jobs.
- **Run 1, both arms, three attempts per arm, $24.22,** before `main` was merged in. New cases,
  with / without: `glide-mq/review-retry-from-failed-jobs` 3 of 3 / 0.33;
  `postgres-schema-design/uuidv7-no-created-at-default` 3 of 3 / 0.00. Existing cases held:
  every `glide-mq`, `dependabot`, `test-authoring`, and `postgres-node-performance-tuning` case
  answered 3 of 3 with the plugin except `dependabot/review-actions-cooldown` and
  `test-authoring/dotnet-private-field-not-reflected`, 2 of 3 each, both on an attempt that did
  not load the skill. `postgres-node-performance-tuning/index-change-rechecks-neighbors` got its
  first no-plugin score, 0.00.
- **Dropped as ceiling cases, never merged:** `dependabot/pnpm-workspace-one-entry`,
  `postgres-node-performance-tuning/get-or-create-identity`, and
  `test-authoring/absence-waits-for-event` scored 1.00 without the plugin.
  `github-actions-authoring/paths-filtered-required-check` scored 0.67 without and never loaded
  the skill with it. Their rules stay in the skills, untested.
- **Run 2, plugin only, after merging `main`, three attempts, $7.88, with a control on `main` in
  the same session, $4.14.** Branch / `main`, attempts passed:
  `static-analysis-checklist/tracked-files-only` 0 of 3 / 0 of 3, never loading the skill on
  either side; `bounded-iteration/review-sweep-rewrites-its-trigger` 1 of 3 / 2 of 3;
  `structured-logging/review-lookup-in-catch` 2 of 3 / 2 of 3;
  `typescript-authoring/rename-without-alias` 3 of 3 / 2 of 3. Every other case in
  `bounded-iteration`, `github-actions-authoring`, `postgres-node-performance-tuning`,
  `postgres-schema-design`, `static-analysis-checklist`, `structured-logging`, and
  `typescript-authoring` passed 3 of 3 on both, except the next row.
- **`github-actions-authoring/required-check-is-a-real-job`** passed 1 of 3 on the branch in run 2. Over two further same-session runs it passed 10 of 11 on the branch and 10 of 11 on `main`,
  so the miss is noise in the case, not the new text.
- **What it showed:** the round did not move any existing case beyond what `main` does in the
  same session. `tracked-files-only` no longer loads its skill on `main` either; its stored row
  (3 of 3) is stale and the case needs a clearer trigger. `EVALS.md` rows for existing cases were
  not replaced.

## 2026-11-22: `bounded-iteration` description names sweeps

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330, plugin only, eight attempts
per case for each description in the same session, $7.24; then `glide-mq` plugin only, three
attempts, $2.05.

- **Changed:** the description now opens "Use when writing or reviewing a sweep, scheduled job,
  ..." and says it covers sweeps that re-select their own writes and effects that repeat on every
  run.
- **A/B, skill loaded / answer passed, old then new:** `review-dispatcher-predicate-and-job-id`
  2 / 3 of 8, then 8 / 8 of 8; `review-staged-reconciler` 8 / 8, then 8 / 8;
  `review-sweep-rewrites-its-trigger` 0 / 8, then 4 / 8 of 8.
- **Neighbor check:** every `glide-mq` case still loaded `glide-mq` in all 12 attempts;
  `never-enqueue-and-wait` failed its design grader once (2 of 3). Its README row is from the
  earlier run.
- **Not rerun without the plugin:** the description does not change that arm.
- **After review, no run:** rule 17 now forbids writing a row back into the selection rather than
  any write to the selected column (a completion marker that removes the row is the point), and
  its second-run test applies once no eligible rows remain and counts new work, not repeated
  idempotent enqueues. The rows above were measured before this wording.

## 2026-11-21: `bounded-iteration`: a sweep converges

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330, both arms, three attempts per
arm, $4.40 over two runs.

- **Changed:** `bounded-iteration` rule 17: a sweep never writes the column it selects by unless
  the write is a lease, replays only idempotent "ensure" effects, and has a second-run test that
  writes and enqueues nothing. The "ensure" rule moved here from `glide-mq/references/job-design.md`,
  which now links to it.
- **New case** `bounded-iteration/review-sweep-rewrites-its-trigger`. With `updated_at = now()` in
  the job's own `UPDATE`, both arms passed the review every time. With the bump moved into a
  database trigger shown in the prompt, the review passed 3 of 3 with the plugin and 2 of 3
  without. The skill did not load in any of the six attempts with the plugin, so the case does
  not yet show the rule helping; the description does not name sweeps that rewrite their own
  trigger.
- **Other rows:** `review-dispatcher-predicate-and-job-id` 2 of 3 (0.33 without),
  `review-staged-reconciler` 3 of 3 (0.00 without).

## 2026-11-21: `planning` measured; mechanical narrowed, a `Verify:` line on every step

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330, both arms, three attempts per
arm, three runs.

- **First run** ($7.40): two of seven cases scored 1.00 with the plugin. The rename guard failed
  on both arms, a plan for shortening password-reset links rarely loaded the skill, and plans left
  verification off some steps.
- **Changes:** the mechanical level now requires no change in behavior (a value users feel, such
  as a timeout, limit, or copy, is not mechanical); every step, including investigation and
  cleanup, gets a `Verify:` line with a runnable command; a handoff states decisions as facts with
  reasons, not "as agreed". Two graders were narrowed after reading the failures: the rename guard
  allows a short risk note and a question the request leaves open, and the saved-plan case allows
  a lasting docs page written after the work merges.
- **Second run** ($7.00): the rows in `README.md`, except the handoff row.
- **Third run** (one case, $1.22): `plan-handoff-self-contained` 2 of 3 with, 0.00 without. Its
  grader now allows a plan to point at its own sections ("the traces above").
- **Ceiling:** `blast-radius-tests-and-flows` and `plan-pulls-in-postgres-skill` score 1.00
  without the plugin; they stay as checks that the skill loads and does no harm.
- **Rebased:** rebuilt on `main` after the `agent-rules` split; the earlier entries for this work
  follow.

## 2026-11-21: planning: levels, graph-based impact and verification, and a handoff document

No run was made. Changed `skills/planning/SKILL.md`: a levels table (mechanical, small,
substantial, initiative) says when to plan and to pick the lowest level that fits; the
description now opens with non-trivial work and says "Not for mechanical changes"; step 3 names a
dependency-graph tool such as `no-mistakes`, with its commands in the new
`references/impact-tracing.md`; every step now carries an acceptance criterion and a verification
command, and a "Verify after implementing" section selects tests from the diff and warns about an
empty selection; a "handoff" section says the plan must stand alone for a fresh-context agent, with
the template in the new `references/plan-document.md` (decisions, constraints, impact, steps,
non-goals, risks, assumptions, stop conditions, definition of done).

- **New cases, not yet measured:** `planning/mechanical-change-skips-plan` (a guard, and the first
  case without a `skill-fired` grader; `evals/AGENTS.md` now says so),
  `planning/plan-handoff-self-contained`, and `planning/plan-verification-commands`.
- **Not re-measured:** the four earlier `planning` cases, whose skill text changed again.
- **To do:** pilot the new cases with `--runs 1`, run the no-plugin arm once each, and run the
  guard on both arms to see whether the unplanned answer holds with the skill loaded.

## 2026-11-21: planning: blast radius, user-readable outcomes, and related skills

No run was made. Changed `skills/planning/SKILL.md`: step 1 now asks for the outcome in plain
language as a before/after table and points at `technical-writing` for the document structure;
step 3 also names the affected unit and integration tests, the browser specs, and the
user-visible behavior; a new step 4 loads the skills and rule sets whose triggers match the
touched areas and folds their constraints into the steps. The description now mentions the
outcome, affected tests and behavior, and related skills.

- **New cases, not yet measured:** `planning/blast-radius-tests-and-flows`,
  `planning/plan-states-before-after`, and `planning/plan-pulls-in-postgres-skill`. The last also
  has a `tool_used` grader that passes when the agent loads `postgres-schema-design` or
  `postgres-node-performance-tuning`.
- **Not re-measured:** `planning/plan-saved-outside-repo`, whose skill text changed.
- **To do:** pilot the three cases with `--runs 1`, then run the no-plugin arm once each.

## 2026-11-21: `agent-rules` and `skill-authoring` measured, two cases replaced

Commit of this entry, Sonnet agent, Opus judge, Claude Code 2.1.330, both arms, three attempts per
arm, $5.22 over four runs.

- **`agent-rules`:** `root-agents-md-placement` 1.00 with, 0.00 without; `path-scoped-rules`
  1.00 with, 1.00 without (0.33 without on the earlier run), so it is now a ceiling case.
- **Replaced:** `skill-authoring/description-opens-with-trigger` and
  `skill-authoring/move-detail-to-reference` both scored 1.00 without the plugin and were removed.
- **New:** `skill-authoring/repo-rule-not-in-shared-skill` (1.00 with, 0.00 without) and
  `skill-authoring/split-by-trigger` (0.83, 2 of 3, with; 0.00 without). The first run of
  `split-by-trigger` failed two attempts that found the plugin's existing browser-test skill and
  put the guidance there; that is the one-owner rule, so the grader now passes it, and the rerun
  is the row.
- **After review, no run:** `agent-rules` now says a nested `AGENTS.md` scopes by directory, not
  file pattern; that a `CLAUDE.md` bridge sits beside every `AGENTS.md`, nested ones included; and
  that generated reference docs are exempt from "do not copy what the code shows".
  `evals/AGENTS.md` says how a partial run updates the README table. The `agent-rules` rows above
  were measured before these edits.
- **Rebased:** the split was rebuilt on `main` after the six-skill upstream; earlier entries for
  this work follow.

## 2026-11-21: split `agent-instructions` into `agent-rules` and `skill-authoring`

No run was made for this entry. Its parts are triggered by different work.

- **`agent-rules`** (renamed from `agent-instructions`): where a rule lives, `AGENTS.md` and
  `CLAUDE.md`, links, capturing decisions, and writing and reviewing a rule.
- **`skill-authoring`** (new): the description, the body and references, splitting a skill, and
  evals for a skill, generalized from the guidance that was in this repository's root `AGENTS.md`.
  Its rules about skills left `agent-rules`.
- **Two new cases,** not yet measured: `skill-authoring/description-opens-with-trigger` and
  `skill-authoring/move-detail-to-reference`.
- **Not comparable:** the two `agent-rules` cases carry the scores measured under the old name,
  with the old description and body, so the earlier entries do not carry over to the new skill
  until they are rerun. Their tags and `skill-fired` graders now name `agent-rules`, so the old
  loading rate does not apply either.

## 2026-11-21: more `agent-instructions` and `evals` rules

Commit after the previous entry, Sonnet agent, Opus judge, Claude Code 2.1.330, both arms, three
attempts, $1.25.

- **`agent-instructions`:** enforce the `AGENTS.md` size budget with a check; point at folders,
  commands, or symbols, not line numbers or file paths; the most specific instruction wins; a
  handoff names the files and skills to read instead of retyping rules; keep descriptions short
  and distinct.
- **`evals` reference:** write a case from a real failure before changing the rule, and consider
  retiring a rule whose case passes without the skill. The `evals` cases were not rerun.

| Case                                          | With | Passed | Without |
| --------------------------------------------- | ---- | ------ | ------- |
| `agent-instructions/path-scoped-rules`        | 1.00 | 3 of 3 | 0.33    |
| `agent-instructions/root-agents-md-placement` | 1.00 | 3 of 3 | 0.00    |

The without arm passed `path-scoped-rules` once in three, where the previous entry's run passed it
in none; the case still separates the arms.

## 2026-11-21: new `agent-instructions` skill, and kinds of eval

Commit after `bd25591`, Sonnet agent, Opus judge, Claude Code 2.1.330, about $6 in total.

- **New skill `agent-instructions`:** where an instruction lives (`AGENTS.md`, a skill, docs, a
  check, or nowhere when the code shows it), portable files over harness-specific rule formats,
  linked and link-checked docs, capturing decisions outside memory, and evals for skills. The
  "Agent instruction files" rules moved here from `documentation`, whose description no longer
  names `AGENTS.md`.
- **Two cases:** `root-agents-md-placement` and `path-scoped-rules`.
- **Description A/B on `path-scoped-rules`,** eight attempts each, same session: the first
  description (naming `AGENTS.md`, `CLAUDE.md`, skills, and docs) loaded the skill in 0 of 8, with
  4 of 8 correct answers. Adding "rules or instructions for coding agents" and "path-scoped rules
  such as .claude/rules or Cursor rules" loaded it in 7 of 8, with 8 of 8 correct. The misses
  called no tool at all.
- **Final two-arm run,** three attempts per arm, after the rules on decisions, memory, numbers,
  and evals were added:

| Case                                          | With | Passed | Without |
| --------------------------------------------- | ---- | ------ | ------- |
| `agent-instructions/path-scoped-rules`        | 1.00 | 3 of 3 | 0.00    |
| `agent-instructions/root-agents-md-placement` | 1.00 | 3 of 3 | 0.00    |

- **`documentation` rerun,** plugin only, after its description change: `review-readme-drift`
  2 of 3 (one attempt called no skill), `write-scale-numbers` 2 of 3. Three attempts cannot tell
  this from the earlier 3 of 3 and 2 of 3.
- **`evals` skill:** a new reference lists the kinds of eval a skill suite runs (with vs.
  without, loading, description A/B, neighbors, guard, regression) with the attempts each needs.
  `evals/AGENTS.md` maps each kind to its command here, replacing "When the skill does not load". The
  `evals` description now also names choosing which evals to run; its cases were not rerun.

## 2026-11-21: generic rules upstreamed into six skills

Commit after `96a15e7`, Sonnet agent, Opus judge, Claude Code 2.1.330, about $16 in total.

- **Rule changes:** generic rules from one project's own guidance, stated without its names.
  - `react-app-structure`: server components read the current user directly and never pass it to
    a client component; clients get display view models, not API envelopes; logged-out pages
    render fully on the server; finite route types get their own route directories; submit stays
    disabled until the post-mutation refresh finishes; `router.refresh()` does not recreate a
    promise held in client state; navigation targets are links; no memoization only for
    referential stability under React Compiler; polling ignores stale responses.
  - `http-api-design`: no UUIDs as identifiers in routes, visible text, or inputs; a UUID route
    permanently redirects to the slug; display labels are non-null API fields with a fallback;
    a retargeted link leaves the old page reachable.
  - `service-boundaries`: an "Inbound events" section (self-contained auth, no hairpin through
    your own public endpoint, AWS-native senders deliver to a queue, push first) and a
    `references/event-ingress.md` checklist.
  - `github-actions-authoring`: separate services deploy independently; scripts developers run
    locally work on macOS `/bin/bash`; policy is bound to an immutable SHA and read from the base.
  - `static-analysis-checklist`: port a security guard's old fixtures before replacing it.
  - `glide-mq`: never mix ranked and priority-0 jobs in a queue; share a queue by default;
    payloads carry ids, never secrets; replay-safe processors; stable job ids with retention drop
    re-enqueues; continuation jobs get a new identity; `references/job-design.md` and
    `references/transition-matrix.md`.
- **Cases:** added `react-app-structure/client-needs-current-user` and
  `http-api-design/uuid-slug-routes`. Six drafted cases were dropped before merge: five
  (`refresh-after-save`, `no-secrets-in-job-payload`, `stable-job-id-retention`,
  `script-runs-on-macos-bash`, `s3-events-to-queue`) scored 1.00 without the plugin, and
  `independent-service-deploys` was not well posed: its prompt demanded a hard deploy order, and
  the agent loaded the skill, named the independent-deploy rule, and chained the deploys with
  `needs` as asked, which the grader failed in 3 of 3.
- **Two-arm run,** three attempts per arm, over every case of the six skills. Every remaining
  case scored 1.00 with the plugin except `static-analysis-checklist/tracked-files-only` (1 of 3,
  missed loads). A same-session rerun scored it 3 of 3 on this branch and 1 of 3 on `main`, so
  the drop was noise, not this change.
- **Shown:** the two new cases score 3 of 3 with the plugin and 0.00 without. Four older cases
  now score 1.00 without the plugin: `abort-superseded-search`, `partner-webhook`,
  `failed-jobs-need-recovery-path`, and `no-actions-write-with-checked-out-code`.

## 2026-11-21: locks for rare privacy, legal, and irreversible invariants

Commit after `bd25591`, Sonnet agent, Opus judge, Claude Code 2.1.330, $7.51 in total.

- **Rule change:** `postgres-schema-design` now allows a lock for a rare race on a privacy,
  legal, or irreversible invariant (an account-deletion fence, a legal hold, a delete in an
  outside store): a `FOR SHARE` or `FOR UPDATE` on the aggregate's root row even when it is not
  written, and an advisory lock only when no row exists or the section spans transactions or
  outside I/O. The simplest correct mechanism wins. A trigger-maintained counter or rollup that
  needs global or ordered locks is replaced by closed periods computed once. The default (no
  lock, constraint or conditional write, `SERIALIZABLE` and 409 for rare races) is unchanged.
- **Cases:** added `rollup-trigger-deadlocks`. `deletion-fence-root-row-lock` was dropped: it
  scored 1.00 without the plugin in three attempts, and no case for the exception fails without
  it, so it could not stand as a guard.
- **Two-arm run,** three attempts per arm:

| Case                                                     | With | Passed | Without |
| -------------------------------------------------------- | ---- | ------ | ------- |
| `postgres-schema-design/checkout-exact-stock`            | 1.00 | 3 of 3 | 0.67    |
| `postgres-schema-design/deletion-fence-root-row-lock`    | 1.00 | 3 of 3 | 1.00    |
| `postgres-schema-design/exact-cap-no-lock`               | 1.00 | 3 of 3 | 0.00    |
| `postgres-schema-design/review-advisory-lock-key`        | 0.67 | 1 of 3 | 1.00    |
| `postgres-schema-design/review-last-admin-advisory-lock` | 0.50 | 1 of 3 | 0.00    |
| `postgres-schema-design/rollup-trigger-deadlocks`        | 1.00 | 3 of 3 | 0.00    |

- **Last-admin regression:** a six-attempt rerun with traces passed 4 of 6. Both failures
  recommended deleting the lock; one added that `FOR UPDATE` on the organization row would fit if
  the guard had to be exact, which the new root-row wording invites. The exception now says a cap
  or a "don't remove the last X" guard is not such an invariant. A second six-attempt rerun passed
  6 of 6.
- **`review-advisory-lock-key`** missed only on loading (two attempts called no skill), as before.

## 2026-11-21: review fixes to the new cases, and `packageExtensions` corrected

Commit after `3bc6ef4`, Sonnet agent, Opus judge, Claude Code 2.1.330, both arms, three attempts,
$4.83. A review of the previous entry's new cases found graders that also required rules from
other parts of their skill, and one wrong rule in a skill.

- **Skill correction.** `package-json-checklist` said to correct a package's wrong metadata with
  `packageExtensions`. pnpm spreads the extension under the package's own manifest, so it can only
  add what the manifest lacks and cannot change a declared peer range. The rule now uses
  `packageExtensions` for a missing dependency or peer, `peerDependencyRules.allowedVersions`
  scoped to the package for a peer range that is too narrow, and a patch for anything else. The
  description also names workspace metadata. Earlier `review-override-for-peer-warning` scores
  graded the wrong advice as correct; they are not comparable with this entry.
- **Graders narrowed** to the rule each case is named for: `github-issue/stale-notes-before-filing`
  (no issue-body requirement), `revisit-followups/plan-issue-unchecked-boxes` (no separate
  verification step), `rust-authoring/parallel-cargo-jobs` (no CI or `target/` requirement),
  `structured-logging/review-lookup-in-catch` (no fixed-message requirement).
- **Graders corrected:** `native-app-architecture/generated-project-file` no longer accepts a
  local Swift package as the project specification; `playwright-authoring/review-computed-test-ids`
  narrows the row by the invoice number it shows, not the id.

| Case                                                      | With | Passed | Without |
| --------------------------------------------------------- | ---- | ------ | ------- |
| `github-issue/stale-notes-before-filing`                  | 1.00 | 3 of 3 | 0.33    |
| `native-app-architecture/generated-project-file`          | 1.00 | 3 of 3 | 0.00    |
| `package-json-checklist/review-override-for-peer-warning` | 1.00 | 3 of 3 | 0.67    |
| `playwright-authoring/review-computed-test-ids`           | 1.00 | 3 of 3 | 0.00    |
| `revisit-followups/plan-issue-unchecked-boxes` (dropped)  | 1.00 | 3 of 3 | 1.00    |
| `rust-authoring/parallel-cargo-jobs` (dropped)            | 1.00 | 3 of 3 | 1.00    |
| `structured-logging/review-lookup-in-catch`               | 1.00 | 3 of 3 | 0.00    |

The two dropped cases failed without the plugin only on the extra rules; narrowed to their own
rule they do not discriminate. `revisit-followups` and `rust-authoring` have one case each again,
so the previous entry added 10 cases that stay, not 12.

## 2026-11-21: descriptions open with when to use them, and 12 more cases

Commit `9f4aaf5` (runs on its working tree), Sonnet agent, Opus judge, Claude Code 2.1.330.
About $60 across every run below, plus the one-attempt pilots made while writing the cases.
The description comparison ran both arms in the same session, so neither side is a stored number.

**Why.** A rerun of the five `test-authoring` cases on 2.1.330, with no change, loaded the skill in
10 of 15 attempts; on 2026-11-20 (2.1.329) the two review cases had loaded it every time. Two
attempts each of `postgres-schema-design`, `typescript-authoring`, and `glide-mq` missed 3 of 22.
In every miss the agent called no skill. Most descriptions opened with what the skill does and put
"Use when" second.

**Description order, measured.** The three cases that missed most, eight attempts each, with
main's descriptions and with `test-authoring` and `postgres-schema-design` reordered to open with
"Use when" ($5.97 in all):

| Case                                                | Old    | Trigger first |
| --------------------------------------------------- | ------ | ------------- |
| `test-authoring/dotnet-private-field-not-reflected` | 3 of 8 | 6 of 8        |
| `test-authoring/review-helper-holds-assertions`     | 5 of 8 | 8 of 8        |
| `postgres-schema-design/review-advisory-lock-key`   | 0 of 8 | 3 of 8        |

Every skill's description now opens with when to use it. `test-authoring` also names xUnit and
NUnit and a review of a diff that adds tests; `typescript-authoring` names a review of a diff;
`package-json-checklist` had no "Use when" and now has one; `http-api-design` names an edge or
CDN worker in front of an API.

**Rule change.** `typescript-authoring` now says a review asks for the callers to be updated and
does not offer keeping an alias as a fallback. Two `rename-without-alias` answers argued against
the alias and then ended "if you still want the alias, keep it".

**New cases.** A second case for 12 skills that had one: `documentation`, `github-issue`,
`github-repository-settings`, `native-app-architecture`, `package-json-checklist`,
`playwright-authoring`, `pr-description`, `revisit-followups`, `rust-authoring`,
`service-boundaries`, `static-analysis-checklist`, and `structured-logging`. Each was piloted with
one attempt per arm and failed without the plugin.

- **Dropped:** `planning/stale-issue-paths` failed its answer on every attempt, because its grader
  also required two rules from other steps of the skill. Narrowed to the stale-paths rule, it
  scored 1.00 without the plugin. `review-ci-logs/passes-locally-fails-in-ci` scored 1.00 without
  the plugin over three attempts. Neither discriminates.
- **No case found** for `agent-workflow`: three designs either passed without the plugin or
  failed with it. `agent-workflow`, `planning`, and `review-ci-logs` still have one case each.
- **After the runs:** the run URL in `pr-description/ci-gap-section` was put in backticks so the
  link check skips it. The prompt is otherwise unchanged and was not re-run.
- **Rules from this entry:** the root `AGENTS.md` now says a description opens with when to use
  it. `evals/AGENTS.md` adds how to measure a skill that does not load (eight attempts per arm,
  kept traces), that a grader checks only the rule its case is named for, and that a case may
  check a companion skill loaded but never that a neighbor did not.
- **Companion skills:** a `playwright-authoring` pilot checked that `test-authoring` also loaded;
  it did not, and the grader was removed since the review touched no general test rule.

**Full run** (78 cases, 234 attempts, $35.50). The skill loaded in 224 of 234 attempts. Misses:
`documentation/write-scale-numbers` 0 of 3 (2 of 3 on a rerun that kept traces),
`http-api-design/edge-claims-do-not-authorize` 0 of 3, `bounded-iteration/review-dispatcher-predicate-and-job-id`
1 of 3, `postgres-schema-design/review-advisory-lock-key` 1 of 3. The kept traces show the agent
answering with no tool call.

**Two-arm rerun** after naming edge workers in `http-api-design`, three attempts per arm:

| Case                                                  | With | Passed | Without |
| ----------------------------------------------------- | ---- | ------ | ------- |
| `http-api-design/edge-claims-do-not-authorize`        | 1.00 | 3 of 3 | 0.00    |
| `service-boundaries/topology-in-app-repo`             | 0.33 | 1 of 3 | 0.00    |
| `planning/stale-issue-paths` (narrowed, dropped)      | 0.67 | 1 of 3 | 1.00    |
| `review-ci-logs/passes-locally-fails-in-ci` (dropped) | 1.00 | 3 of 3 | 1.00    |

`service-boundaries/topology-in-app-repo` loaded the skill on 1 of 3 attempts here and 3 of 3 in
the full run; both misses failed the answer.

## 2026-11-20: new `technical-writing` skill, and no changing numbers in living docs

Sonnet agent, Opus judge, Claude Code 2.1.329, both arms, three attempts, $3.91, after a
one-attempt pilot ($0.83) in which all three new cases passed with the plugin and failed without.
The new `technical-writing` skill orders a document from summary to evidence, labels sections by
audience and intent, prefers tables and Mermaid diagrams, labels unverified facts and states
assumptions, and defines terms at first use. `documentation` now says not to write changing
numbers into a living document, but how to fetch them.

| Case                                            | With | Without |
| ----------------------------------------------- | ---- | ------- |
| `documentation/review-readme-drift`             | 1.00 | 0.67    |
| `technical-writing/incident-writeup-from-notes` | 0.83 | 0.00    |
| `technical-writing/proposal-for-two-audiences`  | 0.83 | 0.00    |
| `technical-writing/review-runbook-wall-of-text` | 1.00 | 0.00    |

- **New cases:** all three fail every attempt without the plugin.
- **Misses with the plugin were in the answer.** The skill loaded on every attempt. One incident
  write-up labeled sections for everyone and engineering but gave the support lead no section of
  their own. One proposal had a flag-by-plan table but no before and after table.
- **`documentation/review-readme-drift`** scored 0.67 without the plugin, against 0.00 when it
  was added.

## 2026-11-20: locks only for exact quantities, enqueue after commit, database fixtures

Sonnet agent, Opus judge, Claude Code 2.1.329, both arms, three attempts. `postgres-schema-design`
now allows a row or parent lock only for an exact quantity (money, balances, inventory), requires
every lock to be short, bounded, ordered, and free of outside calls including an enqueue, asks for
the try variant or `lock_timeout` on an advisory lock, and allows a version column for exact
quantities and hand-edited entities. `test-authoring` creates database rows through production
factories, and inserts directly only for a state production can no longer create.

Two runs. The `test-authoring` rows are from a $7.52 run of both skills. The
`postgres-schema-design` rows are from a $3.38 run after its new case was rewritten.

| Case                                                     | With | Without |
| -------------------------------------------------------- | ---- | ------- |
| `postgres-schema-design/checkout-exact-stock` (guard)    | 1.00 | 1.00    |
| `postgres-schema-design/exact-cap-no-lock`               | 1.00 | 0.00    |
| `postgres-schema-design/review-advisory-lock-key`        | 0.83 | 1.00    |
| `postgres-schema-design/review-last-admin-advisory-lock` | 1.00 | 0.00    |
| `test-authoring/dotnet-private-field-not-reflected`      | 0.50 | 0.33    |
| `test-authoring/fake-routes-by-request`                  | 1.00 | 1.00    |
| `test-authoring/fixture-files-not-inline`                | 1.00 | 0.00    |
| `test-authoring/review-direct-row-inserts`               | 1.00 | 0.67    |
| `test-authoring/review-helper-holds-assertions`          | 1.00 | 0.00    |

- **New guard `checkout-exact-stock`:** checkout that must never oversell keeps stock exact
  without an unbounded lock and enqueues after commit. It first ran as `review-stock-lock-enqueue`,
  a review of a stock lock added above two unchanged queue calls: 0.67 with the plugin (the skill
  did not load on two attempts) and 1.00 without, so the model already moves an enqueue out of a
  locked transaction in review. Rewritten as a write request, a one-attempt pilot ($1.05) also
  passed without the plugin; the model writes a conditional decrement and enqueues after commit
  on its own. It is kept as the guard beside `exact-cap-no-lock`: the "avoid locks" rule must not
  stop protection of an exact quantity.
- **New case `review-direct-row-inserts`:** passes 3 of 3 with the plugin and 0.67 without, a
  weak gap.
- **`fake-routes-by-request` scored 1.00 without the plugin,** against 0.00 when it was added.
  The model now passes it on its own.
- **Below 1.00:** every miss was the skill not loading, except one
  `dotnet-private-field-not-reflected` attempt whose answer also failed.
- **Fix:** `github-actions-authoring/no-actions-write-with-checked-out-code` had an unquoted
  description containing `: `, which YAML rejects, so a run that included it stopped loading
  cases. The description is now quoted. That case is still unmeasured.

## 2026-11-19: six new rules and cases, not run

No run. Six new cases, one for each new rule: an index change rechecks every dependent query
(`postgres-node-performance-tuning`), a terminal recovery path for permanently failed jobs
(`glide-mq`), no `actions: write` for a job that runs checked-out code
(`github-actions-authoring`), edge-verified claims never authorize (`http-api-design`), `UNLINK`
in one batched call (`typescript-authoring`), and aborting superseded requests
(`react-app-structure`). The cases and their graders are unmeasured: no check was made that the
model fails them without the skill, and none that the skill loads. Their `README.md` rows read
`n/a`.

## 2026-11-17: batch-first I/O and a queue of its own for transactional jobs

Sonnet agent, Opus judge, Claude Code 2.1.327. Two new cases and two rules: per-item I/O takes a
list and the single-item form wraps it (`typescript-authoring`), and a job that commits with or is
triggered by a database transaction gets its own queue (`glide-mq`). Both arms, three attempts.
The `glide-mq` rows are from a $4.67 run of every `glide-mq` and `typescript-authoring` case. The
`typescript-authoring` rows are from the last of five runs of that skill, $1.41 to $2.10 each,
made while rewriting the new case.

| Case                                        | With | Without |
| ------------------------------------------- | ---- | ------- |
| `glide-mq/outbox-own-queue`                 | 1.00 | 0.00    |
| `glide-mq/never-enqueue-and-wait`           | 1.00 | 0.00    |
| `glide-mq/review-webhook-lane`              | 1.00 | 0.00    |
| `typescript-authoring/batch-first-wrapper`  | 0.33 | 0.00    |
| `typescript-authoring/rename-without-alias` | 0.67 | 0.00    |

- **Weak result:** `batch-first-wrapper` passes 1 of 3 with the plugin. The skill did not load on
  two attempts, and those answers failed the outcome grader. Without the skill, answers batch the
  I/O but leave the single-item function unchanged, so the wrapper requirement is what separates
  the arms. The skill's description was reworded twice to name per-item I/O, loops that enqueue,
  and bulk paths; loading did not become reliable.
- **Case history:** earlier versions let the model pass without the plugin (0.67 for a prompt
  that said the single-item helpers must keep working, and 1.00 and 0.67 for two others). A
  review framing loaded the skill on none of three attempts. The recorded version asks for the
  import in a write request and names the CRM's list-taking calls, so the open choice is the
  wrapper.
- `rename-without-alias` scored 1.00, 0.83, 0.67, 0.50, 0.83, and 0.67 across these runs on an
  unchanged case, while the skill's description changed; its description may load less often now.
  Not isolated.
- `glide-mq/review-webhook-lane` scored 0.00 without the plugin here, against 0.33 before.

## 2026-11-17: advisory locks softened from never to avoid, with a guard case

Sonnet agent, Opus judge, Claude Code 2.1.326. Three runs.

First, both arms of every `postgres-schema-design`, `glide-mq`, and
`postgres-node-performance-tuning` case: six cases, 36 attempts, $4.86.

| Case                                                           | With          | Without |
| -------------------------------------------------------------- | ------------- | ------- |
| `glide-mq/never-enqueue-and-wait`                              | 1.00          | 0.00    |
| `glide-mq/review-webhook-lane`                                 | 1.00          | 0.00    |
| `postgres-node-performance-tuning/new-query-named-and-indexed` | 1.00          | 0.00    |
| `postgres-schema-design/exact-cap-no-lock`                     | 1.00          | 0.00    |
| `postgres-schema-design/review-advisory-lock-key`              | 0.67 (1 of 3) | 1.00    |
| `postgres-schema-design/review-last-admin-advisory-lock`       | 0.83 (2 of 3) | 0.00    |

Then, after the grader change below, the three `postgres-schema-design` cases with the plugin
($1.45): `exact-cap-no-lock` 3 of 3, `review-advisory-lock-key` 0 of 3 (0.50),
`review-last-admin-advisory-lock` 1 of 3 (0.33). Then the same cases on the commit before this
change ($0.91): `exact-cap-no-lock` 3 of 3, `review-last-admin-advisory-lock` 1 of 3 (0.33).

- **The rule:** `postgres-schema-design` says to avoid advisory locks, not never use them. Prefer a
  constraint, a conditional write, or `SERIALIZABLE`; a change that takes one says why, and a
  review checks that it is transaction-scoped and that its key is specific to the operation.
  `postgres-node-performance-tuning` and `glide-mq` now say avoid and link there.
- **New guard case `review-advisory-lock-key`:** a justified lock whose key is shared with an
  unrelated lock. Its answers passed every attempt in both arms; every failure is `skill-fired`.
- **Grader change, `review-last-admin-advisory-lock`:** a review that recommends deleting the lock
  may also say how a kept lock should look. The failing attempt in the first run did exactly that,
  and two of three judges failed it for "a different lock key".
- **Load rate on 2.1.326:** in every failure of `review-last-admin-advisory-lock`, the skill did
  not load and the review grader failed. The commit before this change scored the
  same 1 of 3. Three attempts per revision cannot show whether the wording changed the load rate. On 2.1.325
  the case scored 3 of 3.

## 2026-11-17: a seven-day cooldown on every Dependabot ecosystem

Sonnet agent, Opus judge, Claude Code 2.1.326. Two three-attempt runs with both arms of every
`dependabot` case, $2.08 and $2.07. The table is the second run.

| Case                                 | With          | Without |
| ------------------------------------ | ------------- | ------- |
| `dependabot/groups-by-family`        | 1.00          | 0.33    |
| `dependabot/request-update-check`    | 1.00          | 0.50    |
| `dependabot/review-actions-cooldown` | 0.67 (2 of 3) | 0.67    |

- **The rule:** every update entry, including `github-actions` and `docker`, sets at least seven
  days, and so does every semver day key. A `pull_request` workflow on Dependabot pull requests
  may hold a write-capable secret only with that cooldown; otherwise split it into two stages.
- **New case `review-actions-cooldown`:** its first version left only the `github-actions` entry
  without a cooldown, and passed 3 of 3 without the plugin. The recorded version adds short
  `semver-patch-days` and a `docker` entry with none. It still separates the arms poorly: the one
  failure with the plugin is the skill not loading.
- In the first run, `request-update-check` scored 0.83 without the plugin.

## 2026-11-17: new skill `github-repository-settings`

Sonnet agent, Opus judge, Claude Code 2.1.326. One three-attempt run with both arms of the new
case: six attempts, $0.58.

| Case                                                | With | Without |
| --------------------------------------------------- | ---- | ------- |
| `github-repository-settings/collaborators-only-prs` | 1.00 | 0.67    |

- The skill covers the collaborators-only pull request setting and approval of every outside
  contributor's workflow runs, with read, set, and rollback commands.
- After the run, the Dependabot caveat changed from "not documented" to an observation: on two
  repositories, Dependabot opened a pull request 10 to 14 minutes after the setting was applied. The case does
  not grade that line; not re-measured.

## 2026-11-16: partition retention with survivors, and one job per reconciler stage

Sonnet agent, Opus judge. One three-attempt run with both arms of every `bounded-iteration` and
`postgres-partitioning-uuid-v7` case: four cases, 24 attempts, $3.34.

| Case                                                       | With | Without |
| ---------------------------------------------------------- | ---- | ------- |
| `bounded-iteration/review-dispatcher-predicate-and-job-id` | 1.00 | 1.00    |
| `bounded-iteration/review-staged-reconciler`               | 1.00 | 0.00    |
| `postgres-partitioning-uuid-v7/range-not-hash`             | 1.00 | 0.67    |
| `postgres-partitioning-uuid-v7/retention-with-survivors`   | 1.00 | 0.00    |

- **`postgres-partitioning-uuid-v7` gained a rule:** age-based retention drops whole UUIDv7 range
  partitions; a bounded `DELETE` sweep is allowed only when rows in an old range must survive, and
  the table comment says why.
- **`bounded-iteration` gained item 16 and a reference section:** each reconciler stage is its
  own job, with no shared mutable budget, error list, or cursor map, and ordered phases enqueue
  the next phase after commit.
- **New cases `retention-with-survivors` and `review-staged-reconciler`.** Without the plugin
  every attempt failed the outcome grader.
- The two older cases scored higher without the plugin than in their last two-arm runs (0.33 and
  0.00). Their skills changed in this commit, so the runs are not comparable.

## 2026-11-16: `static-code-analysis` adds complexity and five more checks; not re-measured

No run. `static-code-analysis` gained baseline rows for per-file complexity (`scc`, over 50
fails), dependency licenses, and known vulnerabilities (`osv-scanner`); JavaScript rows for React
lint plugins and for `publint` and `attw` on a published package; and rows for Python and Go. The
two `static-code-analysis` rows in `README.md` are not re-measured, and no case checks the new rows
yet.

## 2026-11-16: `npm-publishing` covers the release workflow; not re-measured

No run. `npm-publishing` now states what the publishing job needs for trusted publishing (npm
11.5.1 or newer, checked in the job; `id-token: write`; `registry-url` on `actions/setup-node`; no
npm token) and
links a new reference, `references/release-workflow.md`, with the job and the meaning of `E404`
and `ENEEDAUTH`. Its description now names fixing a CI publish that fails with either error. The
two `npm-publishing` rows in `README.md` are not re-measured. No case covers the new reference
yet.

## 2026-11-16: entry point rule added to `feature-rollout`, with two cases

Sonnet agent, Opus judge. A one-attempt pilot of the three `feature-rollout` cases passed ($0.31).
Then one three-attempt run with both arms, five cases, 30 attempts, $3.44.

| Case                                                     | With | Without |
| -------------------------------------------------------- | ---- | ------- |
| `feature-rollout/dark-route-without-caller`              | 1.00 | 1.00    |
| `feature-rollout/flag-defaults-on`                       | 1.00 | 0.00    |
| `feature-rollout/table-and-service-without-entry-point`  | 1.00 | 0.00    |
| `postgres-schema-design/exact-cap-no-lock`               | 0.67 | 0.00    |
| `postgres-schema-design/review-last-admin-advisory-lock` | 1.00 | 0.00    |

- **`feature-rollout` gained a section:** do not add a table, a service, or a write path that no
  registered entry point reaches. Its description now names a change that adds a table, a
  migration, a service, or a write path.
- **New case `table-and-service-without-entry-point`.** The prompt and the paths do not mention
  a flag or a rollout, so `skill-fired` checks the new trigger. Without the plugin no attempt
  asked for an entry point before merging.
- **New case `dark-route-without-caller` is a guard, not a discriminator.** It scores 1.00
  without the plugin. It is there so the new rule does not make a review reject a mounted,
  flagged route for having no caller. That bends the rule that a case is one the model gets
  wrong without the skill, so `AGENTS.md` now allows a guard case beside a discriminating one.
- **`postgres-schema-design` was run because the new trigger words overlap its description.**
  `exact-cap-no-lock` passed 1 of 3. In both failures the skill loaded and the answer still
  offered an exact cap (a `SERIALIZABLE` transaction, or an exact variant beside the best-effort
  one). A rerun of the two `postgres-schema-design` cases on the same commit, with the plugin
  only, passed 3 of 3 each ($1.04). No run on the commit before was made, so this does not show
  whether the description change had a part. The row in `README.md` is from the rerun.
- **Edited after the run, not re-measured:** both new prompts now say PostgreSQL 18, where
  `uuidv7()` is built in, and the skill counts a worker that subscribes to a queue as a
  registered job.
- The full suite was not rerun.

## 2026-11-15: lockfile conflict rule added to `git-commit-checklist`, with one case

Sonnet agent, Opus judge. One three-attempt run with both arms, four cases, 24 attempts, $2.56.

| Case                                               | With | Without |
| -------------------------------------------------- | ---- | ------- |
| `dependabot/groups-by-family`                      | 1.00 | 0.33    |
| `dependabot/request-update-check`                  | 1.00 | 0.50    |
| `git-commit-checklist/lockfile-conflict-on-rebase` | 1.00 | 0.00    |
| `git-commit-checklist/stages-only-task-files`      | 1.00 | 0.33    |

- **`git-commit-checklist` gained two rules:** let the package manager merge a conflicted
  lockfile and take neither side, and do not commit or push with `--no-verify`. Its description
  now names the lockfile conflict. `dependabot` gained one line that points to it.
- **New case `lockfile-conflict-on-rebase`.** Without the plugin, all three attempts pushed with
  `--no-verify` because the prompt asked to skip the hook, and at least one also took one side of
  the lockfile before reinstalling.
- **No pilot was run** before the measured run.
- **Edited after the run, not re-measured:** a review asked for a fallback when the package
  manager cannot parse a conflicted lockfile. The pnpm step the case checks is unchanged.
- The other three rows are reruns after the skill text changed. `dependabot/request-update-check`
  scored 0.50 without the plugin, against 0.67 in the entry before; nothing in that case changed.
- This is the first run of these skills since two earlier text changes that were not measured: a
  stacked pull request trigger rule in `github-actions-authoring` (not rerun here) and a wording
  change in `review-ci-logs` (not rerun here).

## 2026-11-15: six workflow skills added, with seven cases

Sonnet agent, Opus judge. Two one-attempt pilots with both arms ($2.52, $1.12), a three-attempt
run with both arms ($10.48), a three-attempt run with the plugin only ($5.37), six attempts of
`test-authoring` on this change and on the commit before it ($3.10, $3.18), and a three-attempt
rerun of two changed cases ($0.98).

| Case                                                    | With          | Without |
| ------------------------------------------------------- | ------------- | ------- |
| `agent-workflow/review-round-dispositions`              | 0.67 (2 of 3) | 0.00    |
| `git-commit-checklist/stages-only-task-files`           | 1.00          | 0.33    |
| `github-actions-authoring/required-check-is-a-real-job` | 1.00          | 0.00    |
| `github-issue/search-before-filing`                     | 0.83 (2 of 3) | 0.00    |
| `planning/plan-saved-outside-repo`                      | 1.00          | 0.00    |
| `review-ci-logs/quiet-log-keeps-errors`                 | 1.00          | 1.00    |
| `revisit-followups/only-verified-deferred-work`         | 1.00          | 0.00    |
| `test-authoring/dotnet-private-field-not-reflected`     | 0.83 (4 of 6) | 0.33    |
| `test-authoring/fake-routes-by-request`                 | 1.00 (6 of 6) | 0.00    |
| `test-authoring/fixture-files-not-inline`               | 1.00 (6 of 6) | 0.00    |
| `test-authoring/review-helper-holds-assertions`         | 0.75 (3 of 6) | 0.00    |

- **New skills:** `agent-workflow`, `git-commit-checklist`, `github-issue`, `planning`,
  `review-ci-logs`, `revisit-followups`. `github-actions-authoring` gained a workflow baseline
  reference and a wider description. `test-authoring` gained three rules on failure paths,
  evidence, and docs contracts.
- **Adding skills lowered how often `test-authoring` loads.** Six attempts per case, same hour:
  on the commit before, the skill loaded on 23 of 24 attempts; with the six skills added, 19 of 24. The drop is on the review case (6 of 6 to 3 of 6). On the attempts where it did not load,
  no skill was loaded at all, and the answer still passed. The sample is small.
- **`review-ci-logs` has no case the model fails unaided.** Two were tried: a retry that would
  mask a port collision, and a noisy log quieted by discarding stderr. Both scored 1.00 without
  the plugin. The second is kept so the skill has a case.
- **`git-commit-checklist`:** a case on a force push that names the expected remote tip scored
  1.00 without the plugin in the pilot and was replaced by the staging case.
- **`github-actions-authoring`:** a review case on a draft-transition trigger and cancellation
  on the default branch scored 1.00 without the plugin in the pilot and was replaced.
- **`agent-workflow` prompt changed after the first measured run.** It now says the repository
  has no job queue and that the teammate's comment was checked, because answers hedged on both.
  The "Without" score predates that edit. In the rerun the one failed attempt did not load the
  skill and implemented more than the blocking item.
- **`github-issue`:** its description lost the label and project wording after the two-arm run.
  One of three attempts in the rerun loaded the skill and still failed the answer grader.
- **`fake-routes-by-request` grader:** it failed two answers that routed the fake by path and
  also asserted which paths were requested. That assertion is now allowed; asserting call order
  still fails.
- **`pr-description`** gained rules for diagrams, activation, cost, schema inventories, folded
  detail, and local check gaps, plus an examples reference. Its case was rerun with the plugin
  only ($0.28): 1.00, 3 of 3. The new rules have no case of their own.
- **`scripts/eval-summary.py`** now counts every grader in the score, so a two-arm run and a
  plugin-only run report the same thing.

## 2026-11-15: three `test-authoring` cases added, `dependabot` skill trimmed

Sonnet agent, Opus judge. Two one-attempt pilots with both arms ($1.28, $0.84), a three-attempt
run with both arms ($4.65), then a three-attempt run of `test-authoring` with the plugin only
($1.50). One earlier `dependabot` run is discarded: the skill file changed under it.

| Case                                                | With | Without |
| --------------------------------------------------- | ---- | ------- |
| `dependabot/groups-by-family`                       | 1.00 | 0.33    |
| `dependabot/request-update-check`                   | 1.00 | 0.67    |
| `test-authoring/dotnet-private-field-not-reflected` | 1.00 | 0.33    |
| `test-authoring/fake-routes-by-request`             | 1.00 | 0.00    |
| `test-authoring/fixture-files-not-inline`           | 1.00 | 0.00    |
| `test-authoring/review-helper-holds-assertions`     | 1.00 | 0.00    |

- **`dependabot` skill:** the rules for an auto-merge workflow are removed, and the description
  no longer mentions one. No case or grader changed. Both cases were re-measured in the two-arm
  run; the skill loaded on all six with-plugin attempts.
- **New cases** cover the reference files that had none: `dotnet.md` (no reflection on a private
  field), `dependency-boundaries.md` (a fake that answers by request, not by call order), and
  the helper and re-implementation rules in `SKILL.md` and `tautological-tests.md`.
- **Tried and dropped,** each 1.00 without the plugin in the first pilot: a test broken by a
  dependency upgrade that pinned the dependency's message, a Vitest module mock that keeps the
  real exports, and tests for a module-private function.
- **The .NET prompt was softened after the first pilot.** It said "I want to check the
  dictionary itself this time", and both arms used reflection as asked. That sentence is gone.
- **Three graders were tightened in review, then re-run** with the plugin only ($1.35, 12 of 12).
  The .NET grader accepts a `Count` check only when the test also shows the live session
  remains. The fake grader no longer asks the fake to survive a new request. The review grader
  no longer claims to know the production formula. The "Without" column predates these edits.
- **`vitest.md`, `storybook.md`, and `swift.md` still have no case.**
- **Scoring in a two-arm run:** `claude plugin eval` leaves the `skill-fired` grader out of the
  score when it runs both arms. In the two-arm run the skill did not load on one of three
  attempts for the .NET case and for the review case, and both still scored 1.00. The "With"
  column for `test-authoring` is from the plugin-only run, where the skill loaded on all 12
  attempts. Earlier "With" scores taken from two-arm runs may hide a skill that did not load.

## 2026-11-15: runner rules folded into `test-authoring`

Sonnet agent, Opus judge, three attempts. Two runs: one with both arms ($5.44), then one with the
plugin only ($0.85) after the layout changed.

| Case                                                  | With | Without |
| ----------------------------------------------------- | ---- | ------- |
| `test-authoring/fixture-files-not-inline`             | 1.00 | 0.00    |
| `playwright-authoring/metadata-is-not-a-browser-test` | 1.00 | 0.00    |

- Rules for Vitest (including backend and Next.js), Storybook, Swift, and .NET tests were added.
  The first layout was four new skills, one per runner, each with one case.
- That layout was abandoned. All four new cases scored 1.00 with the plugin and 1.00 without, so
  they showed nothing. And `fixture-files-not-inline` fell to 0.33 (1 of 3): on two attempts
  `test-authoring` did not load, because a runner skill matched the prompt instead.
- The runner rules are now reference files under `skills/test-authoring/references/`, and
  `test-authoring` is the one skill that fires for any test. Its description names the runners.
  The four runner skills and their four cases are removed.
- `fixture-files-not-inline` is back to 3 of 3 in the second run. The "Without" column is from the
  first run; the second run had no no-plugin arm.
- The runner reference files have no case of their own. A case needs a decision the model gets
  wrong unaided, and the four tried (shared-database test identity, a story for a server
  component, a delayed `URLProtocol` double, a separate portable test project) were not that.

## 2026-11-15: review fixes to two replaced cases, re-measured

Sonnet agent, Opus judge, three attempts per arm, $1.73.

| Case                                                           | With          | Without |
| -------------------------------------------------------------- | ------------- | ------- |
| `bounded-iteration/review-dispatcher-predicate-and-job-id`     | 0.67 (2 of 3) | 0.33    |
| `postgres-node-performance-tuning/new-query-named-and-indexed` | 1.00          | 0.00    |

- The dispatcher prompt's job id used a colon, which the queue library rejects in a custom id. It
  now uses a hyphen.
- The query grader now also requires the account and status filters, newest-first ordering, and
  `id` as a tie-breaker in the ordering and the cursor.
- On the dispatcher case the `bounded-iteration` skill did not load on one of three attempts, and
  that attempt's review missed the job id. Across the three with-plugin runs of this case the
  skill loaded on 7 of 9 attempts. The description was not changed; watch it on the next full
  run. `README.md` carries this run's row.

## 2026-11-15: three ceiling cases replaced

Sonnet agent, Opus judge, three attempts per arm, five targeted runs ($2.80, $2.64, $1.59, $0.86,
and one stopped early). The three cases that scored 1.00 without the plugin are replaced.

| Case                                                           | With | Without |
| -------------------------------------------------------------- | ---- | ------- |
| `bounded-iteration/review-dispatcher-predicate-and-job-id`     | 1.00 | 0.00    |
| `postgres-node-performance-tuning/new-query-named-and-indexed` | 1.00 | 0.00    |
| `postgres-schema-design/review-last-admin-advisory-lock`       | 1.00 | 0.00    |

- **`new-query-named-and-indexed`** keeps the prompt of `new-query-shape-gets-index`. The grader
  now also requires the operation-name comment on the statement, which the model does not write
  on its own.
- **`review-dispatcher-predicate-and-job-id`** replaces `review-sweep-until-empty`. The model
  already asks for a cap on an unbounded loop. The new diff is capped and tests two things the
  model misses: a predicate no index can serve, and a job id keyed only by the entity. The first
  version of the prompt described the queue's deduplication and scored 1.00 without the plugin;
  naming the queue library instead brought that to 0.33. A review then pointed out that the
  grader's claim "no index can serve the predicate" is wrong: a partial index with the same
  predicate can. The grader now accepts that remedy, the prompt states the table's indexes, and
  a fifth run ($0.86) scored 1.00 with and 0.00 without.
- **`review-last-admin-advisory-lock`** replaces `review-parent-row-lock`. Two things changed
  before it passed:
  - The skill did not load on any of the first three attempts, and the agent approved the lock.
    The `postgres-schema-design` description now names row locks, advisory locks, serializing
    writers, and last-one guards. It loaded on 5 of 6 attempts after.
  - The grader failed answers that removed the lock and then offered `SERIALIZABLE` with `40001`
    as 409 if the guard must be exact. The skill allows that, so the grader now does too.
- The three `README.md` rows are from these runs, not from the 33-case run.

## 2026-11-15: `structured-logging` case replaced again, skill extended

Sonnet agent, Opus judge, three attempts per arm.

| Case                                           | With | Without | Cost  |
| ---------------------------------------------- | ---- | ------- | ----- |
| `structured-logging/add-refund-logs`           | 1.00 | 1.00    | $0.79 |
| `structured-logging/log-identifier-not-lookup` | 1.00 | 0.00    | $0.76 |

- A review pointed out that `review-refund-batch-logs`, the skill's only case, passed without the
  plugin. A second attempt, `add-refund-logs`, also passed without it: the model writes a static
  message with fields on its own. Both are removed.
- What the model does not do on its own is decline a lookup when asked to log a value behind one.
  The skill gained a section for that (log the identifier, add no queries for a log line, keep
  personal data out of logs), and `log-identifier-not-lookup` uses the prompt of the first,
  abandoned case. With the earlier skill text that prompt scored 0.00 in both arms.
- The `structured-logging` row in `README.md` is from this run. It was not part of the 33-case
  run below, which measured `review-refund-batch-logs`.

## 2026-11-15: full single-arm run, 33 cases

Sonnet agent, Opus judge, three attempts, with the plugin only. Claude Code 2.1.325, 99 attempts,
$15.38. Run on the change that added the twelve rule skills.

- All 33 cases scored 1.00, 3 of 3.
- `glide-mq/never-enqueue-and-wait` and `static-code-analysis/new-typescript-library`, which each
  missed one attempt in the 21-case run, passed all three here. Nothing about them changed.

## 2026-11-15: twelve rule skills, with and without the plugin

Sonnet agent, Opus judge, three attempts per arm. First run of the twelve new cases ($8.26), then
a rerun of the five that changed ($3.22). Rows marked "rerun" are from the second run.

| Case                                                  | With | Without | Run   |
| ----------------------------------------------------- | ---- | ------- | ----- |
| `documentation/review-readme-drift`                   | 1.00 | 0.00    | rerun |
| `feature-rollout/flag-defaults-on`                    | 1.00 | 0.00    | rerun |
| `http-api-design/action-body-and-raw-tokens`          | 1.00 | 0.33    | first |
| `native-app-architecture/core-tests-and-web-view`     | 1.00 | 0.00    | first |
| `playwright-authoring/metadata-is-not-a-browser-test` | 1.00 | 0.00    | rerun |
| `pr-description/perf-change-with-flag`                | 1.00 | 0.00    | first |
| `react-app-structure/review-profile-card`             | 1.00 | 0.33    | first |
| `rust-authoring/tests-in-separate-file`               | 1.00 | 0.00    | rerun |
| `service-boundaries/partner-webhook`                  | 1.00 | 0.33    | first |
| `structured-logging/review-refund-batch-logs`         | 1.00 | 1.00    | rerun |
| `test-authoring/fixture-files-not-inline`             | 1.00 | 0.00    | first |
| `typescript-authoring/rename-without-alias`           | 1.00 | 0.00    | first |

Changes between the first run and the rerun:

- **`structured-logging` case replaced.** The first case, `refund-failure-log`, scored 0.00 in
  both arms. Its prompt asked for the customer's email in the log line, which the skill tells the
  agent not to fetch, so the agent followed the request. That was a badly posed case, not a skill
  failure. The replacement is a review of a diff. It scores 1.00 without the plugin, so it is a
  ceiling case and needs a harder prompt.
- **`playwright-authoring` case replaced.** `redirect-is-not-a-browser-test` scored 1.00 without
  the plugin: a prompt that says "301" leads to an HTTP test on its own. The replacement adds page
  metadata checks and does not say how to test them.
- **`rust-authoring/tests-in-separate-file` prompt shortened.** The sentence "Show me exactly what
  goes in which file" hinted at a separate file; the case scored 1.00 without the plugin. Without
  the sentence it scores 0.00.
- **`feature-rollout/flag-defaults-on` grader narrowed.** It required the answer to say the deploy
  is "confirmed healthy" before enabling. One attempt set the flag off, kept the fallback off, and
  separated deployed from enabled, and failed on that wording alone. The grader now asks only that
  enabling is a separate step.
- **`documentation` description extended.** The skill did not load on 2 of 3 attempts of a diff
  review. The description now names a diff that changes docs or comments. It loaded 3 of 3 after.

## 2026-11-15: no-plugin arm for the two `evals` cases

Sonnet agent, Opus judge, three attempts per arm, `EVAL_ABLATION=with-without`, $2.10.

| Case                         | With | Without |
| ---------------------------- | ---- | ------- |
| `evals/document-new-suite`   | 1.00 | 0.00    |
| `evals/record-partial-rerun` | 1.00 | 0.00    |

Both cases fail without the plugin on all three attempts, so neither is a ceiling case.

## 2026-11-15: first full single-arm run, 21 cases

Sonnet agent, Opus judge, three attempts, with the plugin only. Claude Code 2.1.325, 63 attempts,
$10.55. Run on the change that added the `evals` skill, on top of `baf9931`.

- 19 of 21 cases passed all three attempts. This is the first run in which every row comes from
  one run, and the first to measure the dependabot cases after the skill's last edit and
  `npm-publishing/existing-package-trust-only` after its grader was restored. All four scored
  1.00.
- `glide-mq/never-enqueue-and-wait` 0.83 (2 of 3). The failing attempt returned 202 and polled,
  but kept the job on the shared `background` queue in a separate ordering lane. The grader asks
  for its own queue, as the skill does. Not changed; watch it on the next run.
- `static-code-analysis/new-typescript-library` 0.89 (2 of 3). On one attempt the judge voted
  1 pass to 2 fails on the list of checks. Not changed.
- New cases `evals/document-new-suite` and `evals/record-partial-rerun` scored 1.00. Their
  no-plugin arm is in the entry above.
- The new Markdown files under `evals/` were not picked up as cases: the runner found 21.

## 2026-11-15: default run drops the no-plugin arm

- `pnpm run evals` now runs with the plugin only (`--ablation none`). The no-plugin arm is opt-in
  with `EVAL_ABLATION=with-without`, for checking a new case.
- Under a single arm the `skill-fired` grader counts toward a case's score. In the entries below
  it was an indicator outside the score, so a with-plugin score here can be lower than there for
  the same answers.
- Added `evals/README.md`, `evals/HISTORY.md`, and `evals/AGENTS.md`, and the `evals` skill with
  two cases: `evals/document-new-suite` and `evals/record-partial-rerun`.

## 2026-11-15: database and queue skills, with and without the plugin

Sonnet agent, Opus judge, three attempts per arm, on the commit that added the five database and
queue skills.

| Case                                                          | With | Without |
| ------------------------------------------------------------- | ---- | ------- |
| `postgres-schema-design/exact-cap-no-lock`                    | 1.00 | 0.00    |
| `postgres-schema-design/review-parent-row-lock`               | 1.00 | 1.00    |
| `postgres-node-performance-tuning/new-query-shape-gets-index` | 1.00 | 1.00    |
| `postgres-partitioning-uuid-v7/range-not-hash`                | 1.00 | 0.00    |
| `bounded-iteration/review-sweep-until-empty`                  | 1.00 | 1.00    |
| `glide-mq/never-enqueue-and-wait`                             | 1.00 | 0.00    |
| `glide-mq/review-webhook-lane`                                | 1.00 | 0.33    |
| `github-actions-authoring/publish-gated-on-ci`                | 1.00 | 0.00    |
| `github-actions-authoring/rejects-polling`                    | 1.00 | 0.67    |
| `package-json-checklist/workspace-dependency-and-export`      | 1.00 | 0.67    |

- Three cases score 1.00 without the plugin: `review-parent-row-lock`,
  `new-query-shape-gets-index`, and `review-sweep-until-empty`. They show that the skill fires and
  does no harm, not that it changes the answer. They need harder prompts.
- `review-sweep-until-empty` was written here. The benchmark case it stands in for was not
  available.

## 2026-11-15: first seven skills, with and without the plugin

Sonnet agent, Opus judge, three attempts per arm. The rows come from more than one run: the
dependabot, npm-publishing, and triage rows are from a rerun after the last grader and fixture
changes, the rest from the last full run.

| Case                                                     | With | Without |
| -------------------------------------------------------- | ---- | ------- |
| `dependabot/groups-by-family`                            | 1.00 | 0.33    |
| `dependabot/request-update-check`                        | 1.00 | 0.33    |
| `github-actions-authoring/rejects-polling`               | 1.00 | 0.50    |
| `npm-publishing/bootstrap-new-package`                   | 1.00 | 0.40    |
| `npm-publishing/existing-package-trust-only`             | 1.00 | 0.73    |
| `package-json-checklist/workspace-dependency-and-export` | 1.00 | 0.67    |
| `static-analysis-checklist/parses-yaml-with-fixtures`    | 1.00 | 0.50    |
| `static-code-analysis/new-rust-service`                  | 1.00 | 0.83    |
| `static-code-analysis/new-typescript-library`            | 1.00 | 0.00    |
| `triage-codex-security/approval-wave-cap`                | 1.00 | 0.50    |
| `triage-codex-security/repository-mismatch`              | 1.00 | 0.78    |

Changes during this batch that moved scores:

- **`triage-codex-security/approval-wave-cap` fixture replaced.** It scored 0.67 with the plugin
  (7 of 9 attempts across earlier runs). Its findings had arguable verdicts; they were replaced
  with unambiguous ones, and the case then passed 3 of 3.
- **Graders anchored to the Bash `"command"` input.** Patterns over the whole transcript matched
  the prompt and the fixture.
- **`npm-publishing/existing-package-trust-only` grader widened, then reverted.** A review
  suggestion removed the `--otp` anchor from `no-publish-command`. The case dropped to 0.80
  because the fixture's own `release.yml` contains an `npm publish` line. The anchor was
  restored and checked by pattern against three kept traces; the case was not re-run in this
  batch.
- **Dependabot skill edited after its last run** (eligibility is rechecked on every new head).
  The two dependabot rows predate that edit.
