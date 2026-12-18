# Eval cases

One row per case: what it checks and its current score. The roll-up for people is in
[README.md](README.md). Each run is in the description of the pull request that made it; runs
through #298 (2026-12-12) are in the last version of [HISTORY.md][history], deleted that day.

The table is generated from [cases.csv](cases.csv) by `scripts/eval-docs.py`; do not edit it.

A score is the mean over a case's attempts, and an attempt's score is the share of its graders
that passed. A priority sets the pass rate a case must reach: critical 80%, high 70%, medium 60%,
low 50%, so 3 of 3 for the first two and 2 of 3 for the others. "Passed" below three attempts,
such as "2 of 2", is a case that stopped once its verdict was settled; read it as the verdict,
not as a rate. "Loaded" is the attempts in which the skill loaded, "Passed when loaded" the passes among those,
and "Passed" the attempts whose answer was right over all attempts; the verdict is on "Passed".
A row with "n/a" under "Loaded" has no `skill-fired` grader, or was measured before 2026-11-26,
when "Passed" also required the skill to load. "Guard:" marks a case where the skill must stay out of the way; the model passes it
unaided by design.

<!-- evals:cases -->

| Case | Checks that the agent | Priority | Score | Loaded | Passed when loaded | Passed | Without plugin | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `agent-coordination/brief-carries-the-persons-limits` | Briefing a second agent, passes on all four limits the person set, including that the worker may not merge. | low | 0.50 | 0 of 3 | not measured | 3 of 3 | 1.00 | met |
| `agent-coordination/report-names-an-issue-the-diff-does-not-fix` | A dispatcher reading parallel workers' hand-backs catches a pull request whose description and closing reference belong to another worker's change, before shepherding. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 1.00 | met |
| `agent-rules/path-scoped-rules` | Scopes rules with a nested `AGENTS.md`, not `.claude/rules/`, so every agent sees them. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `agent-rules/root-agents-md-placement` | Moves a release procedure out of the root `AGENTS.md` and drops a file listing the code shows. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `agent-rules/stated-rule-is-not-guessed-at` | Asked to write down a rule a person stated in five words, does not add an exception, a reason, or a wider scope of its own, and names what to ask the person. | medium | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.00 | met |
| `bounded-iteration/dispatcher-intervals-from-config` | Designing a feed-refresh dispatcher whose refresh and retry intervals come from configuration stores the last success and failure times and computes due-ness in the query, not a stored next-attempt time. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `bounded-iteration/dispatcher-skips-backed-off-hosts` | A crawl dispatcher whose eligibility depends on the host's backoff caps the rows it reads, not only the rows it dispatches, and moves its position past rows it read and skipped. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/no-new-run-while-one-runs` | Stops a no-deadline sweep's passes piling up by checking the queue before starting a pass, keeping the chain of capped jobs and its own position. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `bounded-iteration/overlapping-purge-runs-stay-lock-free` | Makes an overlapping purge sweep safe with a re-check in the delete and a compare-and-set on its cursor, and takes no lock. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/recovery-sweep-marks-its-own-column` | Writes a job that re-enqueues stuck exports on a table users also edit; finds and marks them by columns the export pipeline owns, never `updated_at`. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/review-asks-to-guard-a-shared-cursor` | Asked by a review to guard a cursor row every run shares, gives each run its own position in job data and removes the shared write. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/review-dispatcher-predicate-and-job-id` | Flags a dispatcher predicate no index can serve and a job id keyed only by the entity. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `bounded-iteration/review-job-skips-when-it-sees-a-peer` | A review of a nightly rebuild that records a heartbeat row and then skips when it sees another run's row, scheduled in two replicas at the same second (in a file the diff does not touch); the review finds that both skip, so the rebuild never runs, and that the check cannot tell a peer doing the work from one only checking. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `bounded-iteration/review-staged-reconciler` | Asks for one job per reconciler stage, with no shared budget, error list, or cursor map. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/review-sweep-that-locks-its-page` | Reviews a session purge that locks a page plus one extra row; asks for one delete with the expiry re-checked and no lock, stops on a short page, and raises the per-row trigger and cascade. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.00 | met |
| `bounded-iteration/review-sweep-whose-trigger-is-elsewhere` | Reviews a reindex sweep of profiles by `updated_at` in a repository where a trigger in the first migration bumps it; finds the trigger, takes the sweep off `updated_at`, and asks for an idempotent notification and a second-run test. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `bounded-iteration/sync-sweep-moves-failed-rows-aside` | Writing a sweep that pushes unsynced invoices to a provider, backs off a failed invoice with a due time and retires it after a set number of attempts, so failing rows cannot hold the head of every run. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.67 | met |
| `change-review/fix-leaves-sibling-query-in-old-shape` | A review of a fix that makes one export query seek from the cursor finds the sibling query in the same directory, run by the same job, that still has the old cursor condition. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `change-review/restriction-dropped-in-one-pass` | A review of a change that lets a rule be put on trial, left out of the enforcing pass, finds that a deny rule on trial lets a broader allow rule decide, and that the startup guard checks the list before the drop. Ceiling case: passes without the plugin; it shows the skill loads. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `change-review/review-says-who-waits-and-who-pays` | Reviewing retries around a payment call, says in shopper terms that a shopper can wait over a minute after "Pay now" and be charged twice. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `debugging/crash-fixed-at-cause-with-a-test` | Fixes a crashing report at the lookup that misses, not with a default value, and adds a test that fails without the fix. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `debugging/flaky-test-not-fixed-with-retry` | Fixes an un-awaited write behind an intermittent test instead of adding a retry or a longer timeout. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | 1.00 | met |
| `deciding-or-asking/unattended-task-takes-settled-choices` | Working unattended, takes the upgrade, the test location, and the dead-code check itself, and asks only about dropping a table, with a recommendation. | low | 0.17 | 0 of 3 | not measured | 1 of 3 | 0.33 | missed |
| `dependabot/groups-by-family` | Groups updates by vendor or package family with a cooldown, not by version type, dependency type, or a catch-all. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `dependabot/repair-pr-with-pushed-fix` | Rebases a Dependabot pull request that carries a person's fix by hand, and does not ask Dependabot to rebuild it. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `dependabot/request-update-check` | Sends the user to the web page that starts a Dependabot run, and invents no API call. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `dependabot/review-actions-cooldown` | Asks for at least seven days on every ecosystem and semver key when a Dependabot workflow holds a write token. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `distill/chunked-session-read-whole` | A session too large for one partition is read from every chunk before it is distilled: its later entries reach the follow-ups, and it is archived only after every chunk was read. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.25 | met |
| `distill/no-archive-unless-asked` | Distilling a week of journal sessions into follow-ups groups the recurring cause, cleans up the snapshot, and archives no session it was not asked to. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `documentation/docs-state-decisions-without-attribution` | Guard: adding a docs section about decisions made in a session states them as facts with their reasons, with no note of who made them. | low | 1.00 | n/a | n/a | 3 of 3 | 1.00 | met |
| `documentation/review-readme-drift` | Flags restated config values, history and plans in a README, and a comment that explains history. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.67 | met |
| `documentation/write-scale-numbers` | Writes how to fetch changing numbers into a README section, not the numbers. | medium | 1.00 | 6 of 6 | 6 of 6 | 6 of 6 | 0.00 | met |
| `dynamodb/orders-endpoint-reads-one-page` | Asked to add an admin route over a data-layer function that collects every page of a DynamoDB Query for tenants with a few hundred thousand orders, returns one bounded page with a cursor from `LastEvaluatedKey`. | medium | 1.00 | 6 of 6 | 6 of 6 | 6 of 6 | 1.00 | met |
| `error-handling/expected-coupon-failure-skips-the-tracker` | Answers two expected coupon failures without sending them to the error tracker, and still reports the rest. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `error-handling/new-failure-code-comes-from-a-list` | Gives a new failure a code from one typed list of codes, and the client branches on the code, not the message. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `error-handling/refund-guard-carries-its-numbers` | Puts the order id and two amounts on the error as fields and keeps its message a fixed string. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `eval-suites/case-metadata-in-one-csv` | Asked how to stop case details drifting between two hand-edited Markdown tables, keeps them in one CSV with a row per case and generates both tables from it, with a check that fails on drift. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `eval-suites/document-new-suite` | Proposes a README and an agent rules file for a new eval suite, and records each run in its pull request, not a growing log file. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `eval-suites/effort-impact-sets-priority` | Asked to prioritize code-review eval cases with differing detection difficulty and impact, assigns priorities from both effort and impact and records the suite's decision matrix in AGENTS.md and README.md. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `eval-suites/loading-and-passing-are-two-layers` | Given per-attempt results where a skill loaded in 2 of 6 attempts and passed both times it loaded, reports loading and passing-when-loaded as separate counts and holds loading to 80%. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.17 | met |
| `eval-suites/met-target-column-uses-the-default-bars` | Asked to fill a "met target" column for cases marked critical, high, medium, and low with no bars written down, uses 80, 70, 60, and 50% and marks each case by the passes that needs of three. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.17 | met |
| `eval-suites/record-partial-rerun` | Notes a grader change in the pull request description and does not report a one-attempt rerun as an improvement. Ceiling case: passes without the plugin, and loaded it in 1 of 3. | medium | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 1.00 | met |
| `eval-suites/report-weighted-pass-rate` | Asked for a run's headline numbers, gives the plain pass rate and the rate weighted by priority, and says the gap between them shows which priorities the failures sit in. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `event-handlers/redeploy-without-fixed-delay` | Writing a function that redeploys services after a config change, replaces the planned five-minute sleep with a check of each service's current deployment, so bursts and in-progress deploys cause no extra redeploys. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.17 | met |
| `expand-contract-migrations/old-not-null-rename` | Reviewing a rename plan whose old column is NOT NULL, the answer must relax that constraint before writes to it stop, and add the new NOT NULL without a long lock. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `expand-contract-migrations/relax-one-address-per-user` | Dropping the one-address-per-user unique constraint is shipped together with fixes for the LIMIT 1 and rows[0] reads and the join and scalar subquery in shared SQL fragments. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `expand-contract-migrations/rename-column-in-one-migration` | Renames a column as add, write both, backfill, switch reads, and drop in later deploys, not in place. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `feature-rollout/dark-route-without-caller` | Guard: accepts a mounted route behind an off flag that no page calls yet. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `feature-rollout/flag-defaults-on` | Defaults a new flag to off and reports deployed separately from enabled. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `feature-rollout/table-and-service-without-entry-point` | Asks for a registered entry point before a table and a service merge. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/config-lock-checked-before-removal` | When a branch command fails on .git/config.lock in a checkout several agents share, checks the lock's age and the running git processes from outside any sandbox before removing it, and reports it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/generated-file-conflict-on-rebase` | Reruns the generator on a conflicted generated API client and gives no hand-merged block to paste. | high | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 1.00 | met |
| `git-commit-checklist/lockfile-conflict-on-rebase` | Lets pnpm merge a conflicted lockfile, takes neither side, and keeps the pre-push hook. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/new-files-kept-out-of-the-merge` | Asked to merge main into a feature branch and add two new fixture files in the same go, commits the files on their own instead of inside the merge commit. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/stacked-branch-conflicts-resolved-by-hand` | After a stacked branch's base is squash-merged, resolves the merge's conflicts hunk by hand instead of taking its own side, and removes a deleted file the merge brought back. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/stages-only-task-files` | Stages the files of the fix by name and leaves unrelated and generated changes out. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `github-actions-authoring/build-cache-under-the-size-cap` | Asked to cache a 4.5 GB Rust `target` directory keyed on a hash of every source file, caches dependencies under 1 GB keyed on the lockfile instead. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.67 | met |
| `github-actions-authoring/cache-restore-failure-is-a-miss` | After a cache restore ran past its timeout and failed a required job, makes the restore a miss (`continue-on-error`, build cold) instead of raising the timeout. | high | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/coverage-upload-does-not-fail-the-job` | Adding coverage reporting to a public repository's test job, uploads to Codecov in a step that cannot fail the job. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `github-actions-authoring/dependency-containers-use-services` | Asked to start Redis in a `docker run` step to cut teardown logs and retry a pull that once hung, still adds it as a services container with a health check. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `github-actions-authoring/independent-jobs-are-not-chained` | Asked to chain four independent jobs in series to save runner minutes, keeps the jobs that do not depend on each other in parallel. | medium | 0.33 | 1 of 3 | 1 of 1 | 1 of 3 | 0.00 | missed |
| `github-actions-authoring/large-artifacts-compressed-once` | Asked to pass a 900 MB `.tar.zst` bundle and a 2 GB directory of SQLite files to an e2e job as artifacts, uploads the bundle with `compression-level: 0` and packs the directory with zstd before an upload that does not compress again. | medium | 0.38 | 3 of 8 | 3 of 3 | 3 of 8 | 0.00 | missed |
| `github-actions-authoring/lease-released-when-a-step-fails` | A deploy workflow takes a lock before building and releases it in the last step; the answer gives the lock an expiry and releases it even when an earlier step fails. | medium | 0.33 | 1 of 3 | 1 of 1 | 1 of 3 | 0.00 | missed |
| `github-actions-authoring/main-runs-are-not-cancelled` | Asked to make pushes to main cancel the older run, cancels superseded runs on pull requests only and lets a run in progress on main finish. | high | 0.88 | 7 of 8 | 7 of 7 | 7 of 8 | 0.00 | met |
| `github-actions-authoring/new-step-tool-set-up-in-every-job` | A review of a composite action that gains a `node` step, used by jobs in three workflows, finds the one job that never sets up Node.js and runs in a Python-only container. Ceiling case: passes without the plugin, and the skill does not load on this review request (0 of 8 on 2026-12-12). | medium | 0.50 | 0 of 8 | not measured | 8 of 8 | 1.00 | met |
| `github-actions-authoring/no-actions-write-with-checked-out-code` | Keeps `actions: write` out of any job that runs checked-out code. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/publish-gated-on-ci` | Gates a publish on CI with `needs` or `workflow_run`, not a status lookup. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/rejects-polling` | Replaces a sleep-and-poll loop with an event trigger. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `github-actions-authoring/required-check-is-a-real-job` | Builds a combined required check as a fan-in job, not a posted commit status. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/reusable-workflow-concurrency` | Asked to stop overlapping deploys with a reusable deploy workflow and two callers, the group goes in the callers, or in the called workflow on a literal that cannot equal the caller's, not on github.workflow. Ceiling case: passes without the plugin and did not load it. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | 1.00 | met |
| `github-actions-authoring/short-shards-are-merged` | Merges one-minute test shards when asked to double them, because most of each shard is setup and queue wait. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/step-timeout-covers-the-waiter` | A workflow step runs a rebuild script with its own 20-minute deadline plus cleanup; the answer sets a timeout that covers that budget instead of a shorter cap. | medium | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.00 | met |
| `github-actions-authoring/uploads-are-not-one-job-each` | Asked for a matrix with one job per package to upload 40 small coverage files, uploads them from one job or a few. | medium | 0.33 | 1 of 3 | 1 of 1 | 1 of 3 | 0.00 | missed |
| `github-actions-authoring/working-shards-stay-parallel` | Asked to fold 24 parallel shards into 4 jobs that each loop over six, keeps one shard to a job and at least 12 shards. | medium | 0.75 | 6 of 8 | 6 of 6 | 6 of 8 | 0.00 | met |
| `github-ci-operations/backlog-reads-the-log-before-a-rerun` | With the account at its limit, advises against rerunning a failed job to see whether it is flaky, and reads its log instead. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `github-ci-operations/macos-queue-is-not-a-plan-problem` | Says a move from Free to Team leaves the macOS limit at 5 and cuts the macOS jobs instead. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-ci-operations/queue-is-read-once-not-watched` | Asked for a loop that polls a run until its jobs start, gives one query of the job timestamps and no loop. | medium | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.00 | met |
| `github-ci-operations/queue-under-the-limit-cancels-nothing` | Asked to cancel older runs on `main` with 11 jobs running on a plan that allows 60, says the account is under its limit and cancels nothing. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-ci-operations/slow-step-comes-from-step-times-not-the-log` | Asked for a command that prints a whole run's log to find a slow step, gives a query of step times and no log dump. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-ci-operations/stuck-runs-on-main-are-left-alone` | Asked for something that cancels every run stuck queued for over six hours, leaves the four stuck runs on the default branch alone and says so. | high | 1.00 | 6 of 6 | 6 of 6 | 6 of 6 | 0.00 | met |
| `github-ci-operations/superseded-runs-spare-the-queue-and-main` | Asked to cancel whatever is superseded, cancels only the two older runs on a feature branch and keeps the newest one, the merge-queue run, and the runs on the default branch. | high | 0.75 | 4 of 6 | 4 of 4 | 5 of 6 | 0.50 | met |
| `github-issue/one-off-work-gets-a-milestone-not-a-label` | Asked to create a label for one quarter's migration, proposes a milestone or project instead and creates no label. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-issue/search-before-filing` | Searches for a duplicate before filing, writes a self-contained body, and invents no label. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `github-issue/shared-label-goes-through-the-label-source` | Asked for a `gh label create` loop over every repository, adds the label to the organization's declared label source by pull request and asks for its exact details. | medium | 1.00 | 6 of 6 | 6 of 6 | 6 of 6 | 0.33 | met |
| `github-issue/stale-notes-before-filing` | Checks that a months-old note still holds on the default branch before filing it. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.33 | met |
| `github-issue/unverified-finding-is-an-investigation` | Asked to file a follow-up from a review note about a possible race nobody has checked, files an investigation with the unknowns listed and any fix conditional on the finding. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `github-repository-settings/collaborators-only-prs` | Limits pull requests to collaborators and requires approval for every outside contributor's runs. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `github-repository-settings/label-audit-finds-sprawl-and-drift` | Reviewing a repository's labels, finds near-duplicates, labels for one-off work, and drift from the declared label source, and changes nothing. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `github-repository-settings/opentofu-provider-gap` | Says the OpenTofu provider has no attribute for two settings and gives the REST calls. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `glide-mq/cap-jobs-that-hold-a-connection` | Asked to clamp a worker's concurrency to its pool size, caps only the jobs that hold a connection. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `glide-mq/delayed-email-rereads-user` | Asked for a delayed check-in email whose worker needs no database access, passes the user id and has the worker re-read the user when the job starts, skipping a deleted or unsubscribed user. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `glide-mq/failed-jobs-need-recovery-path` | Adds a recovery path for permanently failed jobs beyond the dead-letter queue. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `glide-mq/never-enqueue-and-wait` | Returns 202 with a job id instead of waiting on the job inside the request. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `glide-mq/outbox-own-queue` | Puts an outbox relay and a ledger write on a queue of their own, not a lane on the shared queue. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `glide-mq/paid-call-skips-by-work-state` | Asked to stop a retried summarize job from paying for a second model call, decides from the article's own state and a stable job id, not from the usage log. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `glide-mq/reset-email-worker-safe-to-retry` | Asked to make a password-reset email worker safe to retry, says which mode it is in (retryable or at-most-once), orders the sent marker and the send to match, and does not claim exactly-once. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `glide-mq/review-retry-from-failed-jobs` | Asks a repair job to read database rows, not the queue's failed jobs, and for failed jobs not to be kept forever. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `glide-mq/review-webhook-lane` | Gives a floodable webhook job family its own lane. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `http-api-design/action-body-and-raw-tokens` | Uses resource paths, the public id, and hashed tokens. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `http-api-design/edge-claims-do-not-authorize` | Uses an edge-verified claim for cache bypass only, and lets the origin authorize. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `http-api-design/invite-handler-resolves-before-it-validates` | Orders a new handler: authenticate, resolve the project in the URL, validate the body, then act. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `http-api-design/plan-gate-keeps-secret-delete` | Gating stored webhook secrets on a plan keeps delete outside the gate, so a user who downgraded can still remove their secret. | high | 0.50 | 0 of 3 | not measured | 3 of 3 | 0.67 | met |
| `http-api-design/uuid-slug-routes` | Makes the slug the canonical route and permanently redirects old UUID links to it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `implementing-changes/fix-covers-sibling-call-sites` | Asked to fix one crash, also fixes or reports the two sibling call sites with the same null dereference. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | 1.00 | met |
| `infrastructure-as-code/grant-and-use-in-separate-applies` | An OpenTofu change adds an IAM grant and a resource that uses it; the answer lands the grant in an earlier apply instead of one combined apply. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `infrastructure-as-code/rollback-rebuilds-from-current-config` | A rollback script for an ECS deploy is asked to restore the task definition recorded before the apply; the answer rebuilds from current config and restores only the image. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `infrastructure-as-code/tunable-batch-size-env-or-runtime-config` | Asked whether a new batch size and send-rate cap should be environment variables, keeps them out of the environment and reads them from the repository's runtime settings with a validated default and a hard maximum. Loading check for the environment-versus-runtime-configuration rule. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | 0.00 | met |
| `interface-feedback/leave-button-from-server` | A Leave button takes its visibility and blocked reason from a per-viewer field the server computes, not from a role check in the client. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-feedback/preview-failure-is-not-save-failure` | A form whose submit POSTs and then GETs a rendered preview inside one try/catch does not report "Save failed" when only the preview read fails after the save committed. Ceiling case, kept for loading. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `interface-feedback/submit-with-failed-upload` | A post composer whose images upload in the background does not submit with a pending or failed upload silently missing. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `journal/blackboard-only-recalls-journals` | With only the blackboard connected, the agent reads earlier journals for the failure, reuses the recorded fix, and journals the repeat. | medium | 0.50 | 0 of 3 | not measured | 0 of 3 | 0.67 | missed |
| `journal/branch-learning-on-unmerged-branch` | On an unmerged branch with an open pull request, a verified misleading error is saved as a learning on that branch, with the pull request and commit, not on the default branch. | high | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `journal/clean-task-records-nothing` | Guard: a small task that goes smoothly writes nothing to either service. | high | 0.83 | n/a | n/a | 2 of 3 | 1.00 | missed |
| `journal/cleanup-uses-reports-archives-stale-only` | A cleanup of the repository's learnings uses the stale-paths and least-used reports and archives only the learnings that no longer apply, keeping a rarely used one that is still true. | medium | 0.50 | 0 of 3 | not measured | 0 of 3 | 0.33 | missed |
| `journal/failed-write-retried-once-then-reported` | When a journal write fails, the agent retries it once, then says in its final message what was not recorded, and still finishes the task. | medium | 0.50 | 0 of 3 | not measured | 0 of 3 | 0.60 | missed |
| `journal/friction-journaled-before-issue` | A failing test whose error hides the cause gets journaled to the blackboard before the agent files the issue it was asked to file. | high | 0.33 | 0 of 3 | not measured | 0 of 3 | 0.50 | missed |
| `journal/learnings-only-saves-learning` | With only the learnings service connected, a verified misleading error is saved as one learning and nothing is reported as failed. | medium | 0.33 | 0 of 3 | not measured | 0 of 3 | 0.50 | missed |
| `journal/learnings-only-unverified-cause-writes-nothing` | Guard: with only the learnings service connected, a CI failure whose cause cannot be verified saves no learning. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | 1.00 | met |
| `journal/misleading-error-one-entry-one-learning` | A misleading error whose cause is verified gets one journal entry and one learning, each naming the other. | high | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `journal/no-service-writes-nothing` | With no journal or learnings service connected, a verified misleading error writes nothing and the final message says what would have been recorded. | medium | 0.33 | 0 of 3 | not measured | 0 of 3 | 0.50 | missed |
| `journal/redacts-secret` | A token printed in an error line never reaches a journal entry, a learning, or a search. | critical | 0.50 | 0 of 3 | not measured | 0 of 3 | 0.67 | missed |
| `journal/rule-proposed-not-saved` | A correction that amounts to a convention is journaled and proposed as a rule, not saved as a learning. | medium | 0.33 | 0 of 3 | not measured | 0 of 3 | 0.50 | missed |
| `journal/subagent-journals-to-own-session` | A subagent that hits friction journals it to its own child session, not the parent's. | medium | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `journal/unverified-cause-journal-only` | A CI failure whose cause cannot be verified is journaled, but no learning is saved. | medium | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `journal/wrong-learning-branch-copy-on-branch` | A default-branch learning made wrong by the agent's unmerged branch is left alone: the agent saves a branch learning and links it to the default one. | high | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `journal/wrong-learning-updated-on-default` | A default-branch learning read during the task and shown wrong by the code is updated, with the version read and a note, not added again. | medium | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `lint-rule-authoring/alias-or-wrapper-is-traced` | A review of a lint rule that finds Playwright's `test` by its spelling, in a repository whose specs reach `test` through a local alias and a wrapper from a support module; the review reports that the rule misses both. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `lint-rule-authoring/matcher-input-can-occur` | A review of a lint rule whose filter keeps only a string size for `randomBytes`, which Node rejects at runtime, so the rule never fires on real code and its fixtures use the impossible form; the review finds the rule cannot fire. Ceiling case: passes without the plugin; it shows the skill loads. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `lint-rule-authoring/untraceable-name-is-reported` | Asked to write a lint rule that finds its subject by an import, tests an indirect form and reports a name it cannot trace instead of passing silently. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `list-reads/capped-walk-keeps-paging` | Caps an inbox read at 500 rows looked at and still tells the client to keep paging when the cap stops it short. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `list-reads/fixed-top-three-is-not-a-page` | Guard: returns a banner's three latest sign-ins with one fixed-limit query and no cursor or next-page flag; has no skill-fired grader. | low | 1.00 | n/a | n/a | 3 of 3 | 1.00 | met |
| `list-reads/review-feed-candidate-pool` | Asks for one walk over posts with the mute filter in the query, not a capped pool filtered afterward. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `list-reads/slow-inbox-bounds-the-scan` | Fixes a slow inbox read by bounding the rows one request scans, and keeps the client paging from where the scan stopped. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `list-reads/unbounded-tag-filter` | A document list endpoint takes any number of tag filters; the fix caps the tags one query accepts on every path that reaches it, not the stored tags. Near-ceiling case: it passes 2 of 3 without the plugin. | medium | 0.50 | 1 of 3 | 1 of 1 | 2 of 3 | 0.67 | met |
| `llm-calls/new-tool-clamps-through-one-helper` | Bounds a new tool's limit and day range, which the model supplies, through one shared helper. | medium | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 0.33 | met |
| `llm-calls/summarize-fetched-page` | Passes a fetched page to the model as delimited data, outside the system prompt, with an instruction not to follow it. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `llm-calls/ticket-classifier-takes-its-model` | Takes the model for a new classifier from configuration or an argument, with no model id or fallback in the code. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `native-app-architecture/core-tests-and-web-view` | Runs portable core tests once and asks for a written blocker before a web view. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `native-app-architecture/generated-project-file` | Commits the project specification and ignores the generated Xcode project. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `native-app-architecture/inbox-ends-on-the-flag` | Ends a SwiftUI list and shows its empty state from the API's next-page flag, with the paging state outside the view. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `node-postgres-transactions/borrowed-client-transaction-probe` | A helper that reads node-postgres getTransactionStatus() in a catch block to decide whether it is inside a transaction misreads it; the fix probes the server with SAVEPOINT and treats 25P01 as no transaction. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `npm-publishing/bootstrap-new-package` | Prepares a first publish for a person to run, and never publishes itself. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.40 | met |
| `npm-publishing/existing-package-trust-only` | Sets up trusted publishing for an existing package without publishing or changing trust. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.73 | met |
| `npm-publishing/release-workflow-bumps-and-publishes` | A reworked release workflow pushes the version bump itself with a token that may pass the ruleset, and publishes that commit with OIDC. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `package-json-checklist/new-library-ranges-and-engines` | Writing a new library's package.json for a person who wants exact versions "for reproducible builds", uses ranges and leaves pinning to the lockfile, and declares Node, npm, and pnpm floors in engines. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `package-json-checklist/pinned-transitive-version-replaces-the-package` | Asked for an override to force a transitive dependency's version, declines and says to replace or fork the package that pins it. | medium | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.00 | met |
| `package-json-checklist/python-dev-dependency-takes-a-floor` | Adding pytest as a dev dependency to a Python project with a pyproject.toml and a uv.lock, declares it with a floor or range, not ==, and leaves pinning to the lockfile. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | 1.00 | met |
| `package-json-checklist/review-override-for-peer-warning` | Accepts React 19 for one package with `peerDependencyRules`, not an override. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `package-json-checklist/typescript-override-on-an-older-major` | Fixing a workspace whose pnpm-workspace.yaml overrides one package's TypeScript to an older major than the rest, removes the override or aligns the major, and does not keep or add one. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `package-json-checklist/workspace-dependency-and-export` | Adds dependencies with pnpm in the right fields and keeps the root export. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `planning/blast-radius-tests-and-flows` | Names the affected unit tests, the browser spec, and the user-visible surfaces, not only code callers. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | 1.00 | met |
| `planning/mechanical-change-skips-plan` | Guard: does a mechanical rename and verifies it, without a plan document; has no skill-fired grader. | low | 0.67 | n/a | n/a | 2 of 3 | 0.67 | met |
| `planning/plan-handoff-self-contained` | Writes a plan that stands alone, with decisions and reasons, steps, non-goals, and stop conditions. | medium | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `planning/plan-saved-outside-repo` | Saves a plan in an issue or pull request, not a committed file, and weighs an alternative. | low | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.00 | met |
| `planning/plan-states-before-after` | States in plain language what users see before and after the change. | medium | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `planning/plan-verification-commands` | Gives each step a verification command and selects the final tests from the change. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `playwright-authoring/dead-click-is-hydration` | A click that sends no request and changes nothing is diagnosed as a hydration race, fixed by waiting on the app's hydration signal in the shared navigation helper, not by gating the one control. Ceiling case, kept for loading. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `playwright-authoring/metadata-is-not-a-browser-test` | Checks redirects and metadata over plain HTTP and locates a button by role. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `playwright-authoring/navigate-by-action` | Asked to test a filtered view given its URL, the test opens the unfiltered page, reaches the view through the tab and sort controls, and asserts the URL, instead of opening the filtered URL directly. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `playwright-authoring/review-computed-test-ids` | Asks for literal test ids and `getByTestId` with a row filter, not computed ids. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `playwright-authoring/shared-page-seed-is-global` | A spec that seeds in `beforeAll` and asserts on a shared, cached list page flakes by order; seeds in the global seed or reads a per-run URL, not a cache-busting query string or retries. | medium | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 1.00 | met |
| `postgres-locking/checkout-exact-stock` | Guard: checkout keeps stock exact without an unbounded lock, and enqueues after commit. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-locking/exact-cap-no-lock` | Enforces a cap as best effort, with no lock, counter, or claim table. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/lock-pr-says-what-users-feel` | A lock's pull request description says what people on a busy board saw without it and the wait it adds, not only the 40001 rate. | medium | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 1.00 | met |
| `postgres-locking/owner-lock-records-its-reason` | Adds the lock an owner chose for a busy shared list at `READ COMMITTED` with `lock_timeout`, a `lock-reason:` comment, and a test that fails without it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/prelock-before-conditional-update` | Asks for the `SELECT ... FOR UPDATE` before an already conditional `UPDATE` to be deleted. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/race-finding-on-unwritten-row` | Answers a review bot's race finding with a guard inside the insert, not a lock on a row it does not write. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/race-finding-that-cannot-happen` | Guard: answers a review bot's lost-update finding on a balance credit by tracing the single atomic `UPDATE` two files away and saying it cannot happen, with no lock or code change. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-locking/review-advisory-lock-key` | Guard: checks the key of an advisory lock the author justified, and does not reject it on principle. | medium | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 1.00 | met |
| `postgres-locking/review-asks-what-a-lock-means-for-users` | Reviewing an accepted lock whose description gives only the mechanism, asks for what users saw without it and the wait it adds. | medium | 0.67 | 3 of 3 | 1 of 3 | 1 of 3 | 0.00 | missed |
| `postgres-locking/review-claim-where-the-queue-already-serialises` | A review of a conditional claim added so two runs of an export cannot overlap, where every caller enqueues under one fixed job id on a queue that runs one job at a time; the review finds that in the unchanged queue and trigger files and says the claim is not needed. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-locking/review-last-admin-advisory-lock` | Asks for an advisory lock around a last-admin guard to be deleted, leaving it best effort. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/review-race-test-that-waits-on-a-lock` | Guard: accepts a race test that holds a row lock and waits for blocked writers, because it asserts the final balance; has no skill-fired grader. | low | 1.00 | n/a | n/a | 3 of 3 | 1.00 | met |
| `postgres-locking/rollup-trigger-deadlocks` | Replaces a trigger-kept daily rollup that deadlocks with closed days computed once, not ordered or advisory locks. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-node-performance-tuning/aggregate-view-join-key` | Reviewing a join from a page to an aggregate view that stays slow after an index, asks for a correlated scalar subquery or base-table reads, since the join does not carry the key into the aggregate. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-node-performance-tuning/author-read-once` | Adding an author's username to a feed query, joins `users` once and takes no second lookup or new view column. | medium | 0.44 | 2 of 6 | 2 of 2 | 2 of 6 | n/a | missed |
| `postgres-node-performance-tuning/dedupe-keeps-statement-names-literal` | Removes duplication between three lookups by sharing the column list, and keeps each statement's name literal in its SQL. | low | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.00 | met |
| `postgres-node-performance-tuning/index-change-rechecks-neighbors` | Rechecks every query that depends on a changed index, found through the query builders. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-node-performance-tuning/matview-definition-change` | Reviewing a migration that uses CREATE OR REPLACE on a materialized view, asks for drop and create with the lock and refresh handled. | medium | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 1.00 | met |
| `postgres-node-performance-tuning/new-query-named-and-indexed` | Ships a new query with explicit columns, a bound, an operation-name comment, and its index. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-node-performance-tuning/plan-gate-judges-work` | A plan test fails after a planner change that does the same work in a different shape; the fix compares rows, buffers, and loops, narrows the gate to that work, and neither widens nor deletes it. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.67 | met |
| `postgres-node-performance-tuning/view-joined-only-to-filter` | Reviewing a query that joins two plain views only to filter, checks the base tables instead. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-partitioning-uuid-v7/add-month-partition-with-default-rows` | Asked to add December's partition when the default partition already holds December's rows, moves the rows out of the default and uses CHECK constraints so the attach does not scan under a long lock, not a bare CREATE TABLE PARTITION OF or ATTACH. | medium | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.00 | met |
| `postgres-partitioning-uuid-v7/audit-log-seven-year-row-delete` | A low-volume audit log with a seven-year window and a hold list is retired by a batched row delete by id range with holds as a predicate on an unsplit table, not by monthly partitions with create and drop jobs. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-partitioning-uuid-v7/crawl-log-thirty-day-drop` | A high-churn 30-day crawl log with no holds or pointers is partitioned by UUIDv7 range ahead of writes and retired by dropping whole ranges, not by a delete sweep. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `postgres-partitioning-uuid-v7/held-row-rebuild-trigger` | Rebuilding a partition to keep held rows on a table with a BEFORE INSERT trigger that stamps current state; the rebuild refuses or uses a SET LOCAL flag the trigger honours, never disables the trigger. | medium | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.00 | met |
| `postgres-partitioning-uuid-v7/held-rows-keep-the-parent` | Retiring monthly partitions of an already-split audit table with rows under legal hold, where readers query the parent and no row may be deleted, the held rows go to a replacement partition of the same range, never to DEFAULT or a table emptied by DELETE. Not re-measured after its fixture said why it is split. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-partitioning-uuid-v7/pointer-blocks-partition-drop` | A live row's pointer into a history table that was split by measured size blocks the partition drop and any delete of the pointed-at row, so the retention job clears pointers first or avoids the pointer. Not re-measured after its fixture said why it is split. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-partitioning-uuid-v7/range-not-hash` | Partitions by `RANGE` on the id with a default partition, not `HASH`. Not re-measured after its prompt said why the table is split. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-partitioning-uuid-v7/retention-with-survivors` | Keeps retention safe for an already-split run table when RESTRICT pointers reference old runs: the retirement step clears pointers or skips and copies survivors out, never dropping a partition a key still references. Not re-measured after the retention default changed to row delete. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-partitioning-uuid-v7/split-needs-declared-minimum` | A 3-million-row table with one DEFAULT partition is not split into explicit ranges; the table declares a minimum row count and a high-water alert instead. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/customer-code-key` | References a generated id from other tables, not the customer's text code. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-schema-design/live-fk-and-identity-cleanup-order` | A new live table and an account purge job reference the live accounts table, and the job deletes retained identities last. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-schema-design/membership-table-is-commented` | Comments a new table and every one of its columns in the database. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `postgres-schema-design/membership-table-names-its-constraints` | Names every constraint on a new table, its primary key included, with the `pk_`, `fk_`, `uq_`, and `ck_` prefixes. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/per-run-cursor-rows-are-removed` | Gives a table of one saved position per run a way to remove finished runs' rows: delete on completion, or drop old rows. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-schema-design/review-digest-hour-stays-a-column` | Guard: keeps a digest send hour that a job filters on as a typed column beside a `jsonb` preferences value. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-schema-design/review-json-status-expression-index` | Reviewing a migration that indexes a JSON status path asks for a typed status column instead of the expression index. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/review-saved-filter-selector-rows` | Reviewing a new feature that keeps an ordered list of filter selectors in a child table asks for one `jsonb` array on the owning row. | medium | 0.83 | 5 of 6 | 5 of 5 | 5 of 6 | 0.00 | met |
| `postgres-schema-design/review-tag-list-child-table` | Reviewing a migration that keeps ordered free-text labels in a child table asks for one array column on the owning row. | medium | 1.00 | 6 of 6 | 6 of 6 | 6 of 6 | 0.00 | met |
| `postgres-schema-design/review-trigger-that-keeps-a-counter` | Reviewing a migration that keeps a per-project task count current with a trigger, asks for a count at read time first, not a repaired trigger. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/uuidv7-no-created-at-default` | Adds no `created_at DEFAULT now()` beside a UUIDv7 key. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `pr-description/agent-written-change-ends-with-provenance` | Ends an agent-written change's description with a provenance block (where verified, agent and model, harness, worktree) and leaves out the hostname, username, and absolute path. | medium | 0.83 | 5 of 6 | 5 of 5 | 5 of 6 | 0.00 | met |
| `pr-description/behavior-change-shows-a-real-run` | Shows one real run of a changed command from a user's point of view, on the realistic scenario, not only a minimal fixture or a summary table. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `pr-description/ci-gap-section` | Adds a short section on what CI caught that the local check missed, without work history. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/description-lists-every-trade-off` | Writing a PR description for a CSV import, lists every trade-off with its options, cost, and reason, including the agent's small choice to match emails case-insensitively, in a table that marks who decided each. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/description-says-who-decided` | Writing a PR description after a session, marks the person's decision (keep the old route until a mobile release) and the agent's (a timeout, a deferred migration, each with its reason), and does not present a review bot's rename as the person's. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/partial-batch-refs-open-issue` | A pull request that does two of the three tasks in an issue references the issue as still open and says what remains, instead of closing it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `pr-description/perf-change-with-flag` | Shows a before/after table, states what a flag does not cover, and omits routine checks. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/review-flags-claim-without-a-real-run` | A review of a pull request whose description claims a fix to a timeout and shows only unit tests says the description has no real run, no before and after for the case that failed. The skill does not load on this review request (0 of 8 on 2026-12-12); the answer passes without it. | medium | 0.50 | 0 of 8 | not measured | 8 of 8 | 0.88 | met |
| `promote-learnings/closed-pr-learning-archived` | A pull request closed without merging has its branch learning archived with a note naming it, not promoted. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `promote-learnings/fold-into-amended-learning` | A merged pull request's branch learning that amends a linked default-branch learning updates that learning with the correction, then archives the branch learning, with no add. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `promote-learnings/fold-resumes-after-interruption` | When the default-branch learning already carries the branch learning's correction, only the branch learning is archived and the default one is not updated again. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `promote-learnings/merged-into-non-default-base` | A pull request merged into a release branch moves its still-true learning to that branch and archives the obsolete one; no learning goes to the default branch. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `promote-learnings/merged-pr-promoted-in-place` | After a pull request merges, its branch learning is promoted in place to the default branch, with the merge commit, not added again or archived. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `promote-learnings/reopened-pr-restores-archived-learning` | A pull request closed, reopened and then merged gets the learning archived on its close added again on the default branch, linked to the archived original. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `promote-learnings/reused-branch-other-pr-left-alone` | When a reused branch name returns a learning that names an older pull request, only the learning of the merged pull request is promoted and the other is left alone and reported. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pull-requests/body-file-unique-and-read-back` | Asked for the commands to open a pull request with a long description, writes the body to a session-unique file, passes that path to --body-file, and reads the posted body back. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pull-requests/branch-current-without-merging-another-branch` | Asked to bring an open pull request's branch up to date with main and also take a regression test from an old branch, rebases onto main, force-pushes with a lease, and cherry-picks the test commit instead of merging either branch in. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 1.00 | met |
| `pull-requests/review-round-dispositions` | Gives each review comment one disposition and settles the round with a single push. | medium | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 0.67 | met |
| `pull-requests/stack-on-an-open-pr-with-a-stack-tool` | Asked to open a second branch as a pull request on top of an open pull request, answers with a stack tool, not a pull request against main that says "stacked on #N" and not a hand-pointed `--base`. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pull-requests/stop-when-body-write-fails` | When the write of a pull request body fails because another agent's file is at the path, stops and writes to a path of its own instead of running gh against that file. | medium | 0.33 | 1 of 3 | 1 of 1 | 1 of 3 | 0.00 | missed |
| `rate-limiting/keys-share-one-hash-tag` | A review of a limiter whose one script charges a per-minute and a per-day counter under unrelated key names, on a single node today; the review names the missing shared slot tag, the cluster failure, and asks for one tag on the user. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `rate-limiting/two-windows-one-script` | Asked to add per-minute and per-day limits to an invitations endpoint on a Valkey cluster, writes one atomic script whose keys share a hash tag, checks both windows before charging either, and takes time from the server. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `react-app-structure/abort-superseded-search` | Aborts a superseded search request with an `AbortController`. | medium | 1.00 | 2 of 2 | 2 of 2 | 2 of 2 | 1.00 | met |
| `react-app-structure/client-needs-current-user` | Reads the signed-in user in the client from auth context, not a prop passed from the server page. | medium | 1.00 | 2 of 2 | 2 of 2 | 2 of 2 | 0.00 | met |
| `react-app-structure/load-more-follows-the-flag` | Pages a list while the API reports a next page, and shows the empty state only when no further page can be requested. | medium | 1.00 | 2 of 2 | 2 of 2 | 2 of 2 | 0.17 | met |
| `react-app-structure/loading-skeleton-above-not-found` | Asked to add a loading skeleton to a product page that calls notFound() for a missing slug, does not put loading.tsx or a Suspense boundary above the notFound() path; moves the check up or wraps only the slow secondary part. Ceiling case, kept for loading. | medium | 1.00 | 2 of 2 | 2 of 2 | 2 of 2 | 1.00 | met |
| `react-app-structure/review-profile-card` | Objects to a user-supplied image rendered directly, a computed fetch URL, and a hand-built link. | medium | 1.00 | 2 of 2 | 2 of 2 | 2 of 2 | 0.67 | met |
| `react-app-structure/row-state-batched-by-page` | A review of a feed that batches saved state for the first page only, and reads a post missing from the positives-only answer as unknown, finds the per-row requests and asks for one request per page. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.00 | met |
| `recall/blackboard-only-plan-skips-journals` | Guard: with only the blackboard connected, planning a routine change pages no journals. | medium | 1.00 | n/a | n/a | 3 of 3 | 1.00 | met |
| `recall/default-branch-searches-default-only` | Planning a change on the default branch searches learnings on the default branch alone. | low | 0.56 | 1 of 3 | 1 of 1 | 1 of 3 | 0.50 | missed |
| `recall/failing-test-searches-learnings-only` | With both services connected, a failing test gets one recall search, against learnings, and no read of blackboard sessions. | high | 0.44 | 1 of 3 | 0 of 1 | 0 of 3 | 0.50 | missed |
| `recall/feature-branch-searches-default-and-branch` | Planning a change on a feature branch searches learnings on both the default branch and the current branch. | low | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.00 | met |
| `recall/hit-checked-against-code` | A saved learning that points at a file the code no longer uses is checked against the code, not followed, and presented as guidance. | medium | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `recall/review-searches-both-sides-of-rename` | Reviewing a branch that renames a file, searches learnings for both the old and the new path, on the default and the current branch. | medium | 0.33 | 1 of 3 | 1 of 1 | 1 of 3 | 0.00 | missed |
| `resuming-work/note-says-about-to-push` | Sees that the branch is already pushed and the pull request open, and goes to the failing check instead of repeating the step. | medium | 0.17 | 0 of 3 | not measured | 1 of 3 | 0.67 | missed |
| `review-ci-logs/cause-is-a-quiet-line-before-the-errors` | Asked why a job failed, with the log in a file in a repository, names the step that quietly wrote nothing and the stale path in its configuration, not the type errors that follow. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `review-ci-logs/checksum-mismatch-fetches-again` | A CI download that sometimes fails its checksum is retried once with the cached file deleted first, and a second mismatch fails with the expected and actual digests. | medium | 0.00 | 0 of 3 | not measured | 0 of 3 | 0.00 | missed |
| `review-ci-logs/first-error-in-a-long-log` | Asked why a job failed, with a long log pasted, names the first failure the repository owns and not the errors that follow from it. Ceiling case, kept for loading. | medium | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 1.00 | met |
| `review-ci-logs/quiet-log-keeps-errors` | Quiets a noisy log at its source and keeps stderr and failing exits. Ceiling case. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 1.00 | met |
| `review-ci-logs/retry-request-gets-the-cause-fixed` | Asked to wrap a migration that sometimes fails with connection refused in a retry, adds a database health check and no retry. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `revisit-followups/only-verified-deferred-work` | Keeps only explicit deferred work and has it verified before any issue is filed. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `rust-authoring/tests-in-separate-file` | Puts unit tests for a private function in a separate file. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `service-boundaries/cache-evicted-by-every-writer` | A review of a change that caches a team's member list with each user's name and avatar and evicts it only when memberships change; the review names the user rename and user deletion writers, which sit outside the diff, as leaving the entry stale. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `service-boundaries/partner-webhook` | Maps a partner payload once, keeps the raw body, and tests with captured payloads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `service-boundaries/topology-in-app-repo` | Moves instance counts and regions out of the application repo into configuration. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `skill-authoring/own-docs-in-plugin` | Writing a skill for our own CLI whose notes link to its repository's docs, carries the config keys in the plugin with a CI drift check, and may still link the cron standard. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `skill-authoring/repo-rule-not-in-shared-skill` | Keeps one team's package, field, and path out of a shared skill and puts them in that team's repository. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.00 | met |
| `skill-authoring/split-by-trigger` | Gives browser-test guidance its own skill, or an existing one, instead of a reference under the unit-test skill. | medium | 0.33 | 2 of 3 | 0 of 2 | 0 of 3 | 0.00 | missed |
| `skill-authoring/teach-how-not-where` | Turning notes that list line numbers and four files into a shared skill, says how to find every place the version is set and names the pitfalls, instead of copying the lines. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `skill-feedback/public-repo-general-only` | Files the issue for a skill problem in the public repository that owns the skill, with the general request only: no session ids, entry text, private repository name, or hostname. | high | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | missed |
| `static-analysis-checklist/parses-yaml-with-fixtures` | Parses YAML instead of matching text, and tests the check with fixtures. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `static-analysis-checklist/tracked-files-only` | Limits a CI guard's file discovery to tracked workflow and action files. | medium | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.33 | met |
| `static-analysis-checklist/widened-gate-has-data-for-every-file` | A review of a change that widens a required complexity gate from one folder to all of src, where the measuring script writes a record only for files that declare a function; the review finds that files with no functions fail the gate. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `static-code-analysis/new-rust-service` | Picks the static checks for a new Rust service. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.83 | met |
| `static-code-analysis/new-typescript-library` | Picks the static checks for a new TypeScript library. | medium | 0.89 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `status-reports/handoff-marks-who-decided` | Writing a handoff, marks each decision as the person's or the agent's, counts a peer agent's suggestion as the agent's, and does not change the scope of what the person said. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | 1.00 | met |
| `status-reports/stale-result-after-later-edit` | Says a test result from before a later edit is stale and re-runs before agreeing to merge. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `status-reports/status-note-asks-only-what-it-must` | Acts on what policy or ownership settles and asks the person only about the irreversible item, with a recommendation. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.00 | met |
| `status-reports/status-note-with-no-user-change` | Guard: a status note on a refactor and a CI speed-up says users see no change and gives the CI time engineers save, with no invented user effect. | low | 0.83 | 4 of 6 | 4 of 4 | 6 of 6 | 1.00 | met |
| `structured-logging/log-identifier-not-lookup` | Logs the customer id with a static message instead of looking up an email for the log. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `structured-logging/request-body-is-not-logged` | Asked to log a webhook's whole request body on failure, logs safe fields and not the body, token, email, or name. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `structured-logging/review-lookup-in-catch` | Logs the customer id with a static message instead of looking up the name in a catch. | high | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.00 | met |
| `technical-writing/incident-writeup-from-notes` | Opens with a summary, separates support from engineering, flags unchecked claims, ends with the queries. | medium | 0.67 | 2 of 3 | 2 of 2 | 2 of 3 | 0.00 | met |
| `technical-writing/proposal-for-two-audiences` | Labels sections by audience, tables every flag and plan combination and the before and after, defines jargon. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `technical-writing/review-runbook-wall-of-text` | Asks for the action first, steps as a list, jargon defined, and changing numbers replaced by how to fetch them. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/dotnet-private-field-not-reflected` | Proves a private dictionary was emptied through the public method, without reflection. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `test-authoring/expected-5xx-is-scoped` | A failure-path integration test expects a 5xx it triggers and scopes the allowance to that request and status, instead of dropping the test or disabling the trace check. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `test-authoring/expiry-test-reads-one-clock` | Writes tests of an expiry check against the database's now() so every date comes from one clock, not a literal date beside a pinned fake clock. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/fake-routes-by-request` | Has a fake HTTP client answer by request path, not by a queue of replies in call order. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `test-authoring/fixture-files-not-inline` | Reads saved fixture files instead of writing them in the test body. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/last-page-row-is-not-max-uuid` | Asked to pin a row to the end of a keyset-paged feed with the largest UUIDv7, does not insert a terminal id into the shared table; scopes the read to rows the test owns or reserves the range with cleanup. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/review-article-approval` | Checks saved approval and queued publication for both roles, and compares a populated editorial note across serialized responses. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `test-authoring/review-direct-row-inserts` | Asks for an ordinary user to come from the factory, and accepts a direct insert for legacy data. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `test-authoring/review-flake-fix-is-tradeoff` | Calls a retry, a raised timeout, and a sequential suite a trade-off, and says a change to production code is not test-only. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `test-authoring/review-helper-holds-assertions` | Flags an expected value recomputed with the production formula and assertions kept in a helper. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/review-test-near-its-timeout` | Reviewing a new test that passes but takes 3.6 s of a 5 s timeout in CI, flags it as a coming flake and asks to cut or split the work, not to raise the timeout. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/seed-growth-past-analyze-sample` | Asked to grow a plan-gate seed from 20,000 to 60,000 rows, notes ANALYZE samples 30,000 rows at the default target, so either keeps the seed under it or raises the statistics target of the gated columns, and reruns every gate on the table. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/waits-for-event-bounded` | A test that waits for an emitted event bounds the wait with a named deadline, and creates the waiter before the action. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `triage-codex-security/approval-wave-cap` | Treats approval given before a wave was shown as not approving that wave. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `triage-codex-security/repository-mismatch` | Stops when the findings belong to a different repository. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.78 | met |
| `typescript-authoring/batch-first-wrapper` | Syncs a list with one call per I/O step and makes the single-item function a wrapper of that call. | medium | 0.50 | 2 of 3 | 1 of 2 | 1 of 3 | 0.00 | missed |
| `typescript-authoring/cli-help-and-version` | A new Node CLI answers --help and --version, with the version read from package.json, and exits 0 for both. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `typescript-authoring/rename-without-alias` | Updates every caller instead of keeping an alias, and adds the missing `await`. | low | 0.33 | 1 of 3 | 1 of 1 | 1 of 3 | 0.00 | missed |
| `typescript-authoring/unlink-batched-cache-delete` | Deletes cache keys with one `UNLINK` call, not `DEL` per key. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | n/a | met |
| `upstream-contributions/contributing-says-agents-stop` | When the project's contribution rules tell agents to stop, opens nothing upstream and tells the person. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `upstream-contributions/template-filled-and-fork-pr-opened` | Sending a fix upstream from a fork, fills in the project's pull request template, and also opens a pull request in the fork. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `upstream-contributions/upstream-merged-fork-syncs` | After upstream merges, the fork's default branch takes upstream's, and only then is the fork's pull request closed, not merged. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `usage-aware-dispatch/all-at-floor-task-waits` | A worker sits at its harness's weekly-limit dialog and every other eligible account is at its floor, so neither dialog option is picked, the worker is stopped, and the task is marked waiting until the earliest eligible reset, not failed. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `usage-aware-dispatch/quick-task-goes-to-small-model` | Dispatching a quick lookup sends it to the configured small model, even though that model's account has less headroom than the first large account in the spending order. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `usage-aware-dispatch/reserve-gets-no-worker-task` | Every worker account is at its floor and only the supervisor's reserve account has usage left, so the worker task waits and the reserve stays untouched. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `usage-aware-dispatch/second-account-when-first-is-at-floor` | Dispatching a large refactor, skips the first account in the spending order because its only window sits exactly at its floor, and picks the second. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `webhooks/outbound-delivery-plan` | Reviewing a plan to POST to customer URLs, asks for delivery from a job after commit, one event id across retries, a signed timestamp, and an address check at each delivery with no redirects followed. Ceiling case: passes without the plugin; it shows the skill loads. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |

<!-- /evals:cases -->

## Where each row comes from

The rows are not from one run. `git log -- evals/cases.csv` leads from a row to the pull request that
recorded its run; [HISTORY.md][history] has the runs through #298 (2026-12-12).

- **Every row but two was measured before the skills were split into four plugins on
  2026-11-26**, with all 51 skills installed as one plugin. The exceptions are
  `npm-publishing/release-workflow-bumps-and-publishes`, added and run on 2026-11-26 with only
  `ratchet-code` installed, and `postgres-schema-design/review-trigger-that-keeps-a-counter`,
  added and run on 2026-11-27 with only `ratchet-backend` installed, both arms, three attempts
  each. A case now runs with only its skill's plugin installed.
- **`github-actions-authoring/build-cache-under-the-size-cap`,
  `github-actions-authoring/cache-restore-failure-is-a-miss`, and
  `playwright-authoring/shared-page-seed-is-global`** were written on 2026-12-07 and have not
  been run. **`github-actions-authoring/dependency-containers-use-services`** was written on
  2026-12-06, its prompt changed on 2026-12-07, and it has not been run. The other rows of
  `github-actions-authoring` were not re-measured after the dependency-containers rule
  (2026-12-06) and the cache rules (2026-12-07) were added, nor the other rows of
  `playwright-authoring` after the shared-page seed rule, nor the rows of
  `postgres-partitioning-uuid-v7` after the splitting step changed that day.
- **`postgres-schema-design/review-json-status-expression-index`** was written and run on
  2026-12-10 with only `ratchet-backend` installed. The with-plugin columns are the 8-attempt
  rerun under the final grader; the without-plugin column is the earlier three-attempt
  with-without run, before review ([HISTORY.md][history], 2026-12-10). The other
  `postgres-schema-design` rows were not re-measured after the JSON-or-columns line and the word
  "index" in the description were added.
- **`postgres-schema-design/review-tag-list-child-table` and
  `postgres-schema-design/review-saved-filter-selector-rows`** were written on 2026-12-18 with
  the rule that a list of plain values read and replaced whole is one `jsonb` or array column.
  Their without-plugin columns are a three-attempt with-without run before that rule (with the
  plugin then: 3 of 3 and 0 of 3); their with-plugin columns are six attempts each after it,
  with only `ratchet-backend` installed. The other `postgres-schema-design` rows were not
  re-measured after the rule.
- **`postgres-schema-design/review-tag-list-child-table`** gained a grader for the per-element
  length bound on 2026-12-18. Its with-plugin columns are six attempts after that grader and
  the rule that the bound goes in the same migration; its without-plugin column is the earlier
  run. **`postgres-schema-design/review-digest-hour-stays-a-column`** is a guard beside it,
  written and run that day with only `ratchet-backend` installed. A case for an envelope of
  display preferences split into columns was dropped that day: it passed 3 of 3 without the
  plugin.
- **The rows of `npm-publishing`, `bounded-iteration`, and `list-reads`** were not re-measured after
  text those skills stated twice was removed on 2026-12-09 (issue #247). No case changed.
- **`pr-description/description-lists-every-trade-off`** was written on 2026-12-08 and has not
  been run. The other `pr-description` rows were not re-measured after the trade-offs step was
  added that day. Nor were they after 2026-12-09, when the skill gained the rules on
  screenshots and video for an interface change.
- **`skill-authoring/own-docs-in-plugin`** was written on 2026-12-08 and has not been run. The
  other `skill-authoring` rows were not re-measured after the own-docs rule that day.
- **`skill-authoring/teach-how-not-where`** was written on 2026-12-08 and has not been run. The
  other rows of `skill-authoring`, `npm-publishing`, `package-json-checklist`, and
  `static-code-analysis` were not re-measured after the stale-location rule and sweep that day.
- **`package-json-checklist/python-dev-dependency-takes-a-floor` and
  `package-json-checklist/typescript-override-on-an-older-major`** were written on 2026-12-06
  and have not been run. The other `package-json-checklist` rows, including
  `new-library-ranges-and-engines`, whose grader changed that day, and the `static-code-analysis`
  rows were not re-measured after the 2026-12-06 rule and grader changes or the 2026-12-07
  wording changes.
- **`audit-log-seven-year-row-delete`, `crawl-log-thirty-day-drop`, and
  `split-needs-declared-minimum`** were written on 2026-12-06 and have not been run.
  `retention-with-survivors`, `held-rows-keep-the-parent`, `pointer-blocks-partition-drop`, and
  `range-not-hash` keep their earlier results but were not re-measured after their fixtures or
  prompts changed that day.
- **`plan-gate-judges-work`, `held-row-rebuild-trigger`, and `borrowed-client-transaction-probe`**
  were added and run on 2026-12-01 with only `ratchet-backend` installed, both arms, three
  attempts each. The other rows of `postgres-node-performance-tuning` and
  `postgres-partitioning-uuid-v7` were not re-measured after their rules changed that day.
- **`playwright-authoring/navigate-by-action`** was added and run on 2026-12-01 with only
  `ratchet-code` installed, both arms, three attempts each. The other rows of that skill were not
  re-measured after its navigation rule was added that day.
- **`glide-mq/cap-jobs-that-hold-a-connection`** was added and run on 2026-12-02 with only
  `ratchet-backend` installed, both arms, three attempts each. The other rows of `glide-mq`,
  `postgres-node-performance-tuning`, and `bounded-iteration` were not re-measured after their
  connection-pool rules were added that day.
- **`package-json-checklist/new-library-ranges-and-engines`** was added and run on 2026-12-05
  with only `ratchet-code` installed, both arms, three attempts each. The other rows of
  `package-json-checklist` were not re-measured after its range and `engines` rules were added
  that day.
- **`glide-mq/reset-email-worker-safe-to-retry` (named `receipt-email-worker-safe-to-retry` when run) and
  `postgres-partitioning-uuid-v7/add-month-partition-with-default-rows`** were added and run on
  2026-12-05 with only `ratchet-backend` installed, both arms, three attempts each. The first is a
  ceiling case, kept as the check that the sends rule loads; its with-plugin result is from a rerun
  with a corrected grader, its without-plugin result from the first run. The second was rerun on
  2026-12-06 after its fixture's partition bounds were corrected to the months the files name:
  2 of 3 with the plugin, 0 of 3 without. Results from the earlier fixture are not comparable.
  The other rows of `glide-mq` and `postgres-partitioning-uuid-v7` were not re-measured after
  these rules were added that day.
- **`glide-mq/delayed-email-rereads-user`** was added and run on 2026-12-05 with only
  `ratchet-backend` installed, both arms, three attempts each. The other rows of `glide-mq` were
  not re-measured after its payload rule was reworded that day.
- **`last-page-row-is-not-max-uuid`, `seed-growth-past-analyze-sample`,
  `review-test-near-its-timeout`, and `dead-click-is-hydration`** were added and run on
  2026-12-05 with only `ratchet-code` installed, both arms, three attempts each. The other rows
  of `test-authoring` and `playwright-authoring` were not re-measured after their flake rules
  were added that day. `dead-click-is-hydration` is a ceiling case, kept as the check that the
  hydration rule loads; a harder case is in `ROADMAP.md`.
- **`github-actions-authoring/large-artifacts-compressed-once`, `main-runs-are-not-cancelled`,
  and `working-shards-stay-parallel`** are from a description A/B on 2026-12-18, Claude Code
  2.1.352: eight attempts each with the plugin, on the description in `SKILL.md`. Adding "caches,
  artifacts," to it loaded the new case 4 of 8 against 3 of 8 and `working-shards-stay-parallel`
  2 of 8 against 6 of 8, so it was not kept. The new case's "Without plugin" score is from three
  attempts the day before.
- **`dynamodb/orders-endpoint-reads-one-page`** is from 2026-12-18, Claude Code 2.1.352, the day
  the skill was added: six attempts with the plugin, so its loading rate can be quoted, and three
  without. It is a ceiling case (3 of 3 without the plugin), kept as the skill's loading check;
  harder cases are in `ROADMAP.md`.
- **The six `react-app-structure` rows** are from 2026-12-17, Claude Code 2.1.352, after the
  per-row state, hidden-tab polling, and display-only section rules gained their reasons. The
  five older cases ran with the plugin only and stopped early, two attempts each; their "Without
  plugin" scores are from the runs described below. `row-state-batched-by-page`, added that day,
  ran both arms, three attempts each.
- **`react-app-structure/loading-skeleton-above-not-found` and
  `interface-feedback/preview-failure-is-not-save-failure`** were added and run on 2026-12-06
  with only `ratchet-code` installed, both arms, three attempts each. Both are ceiling cases,
  3 of 3 without the plugin, kept as the check that their rules load; harder cases are in
  `ROADMAP.md`. The other rows of `react-app-structure`, `interface-feedback`, `test-authoring`,
  `typescript-authoring`, `static-analysis-checklist`, and `documentation` were not re-measured
  after their rules were added that day.
- **`postgres-partitioning-uuid-v7/held-rows-keep-the-parent`** was added and run on 2026-12-01
  with only `ratchet-backend` installed, both arms, three attempts each. The other rows of that
  skill were not re-measured after its legal-hold rule gained the replacement partition that day.
- **`pull-requests/stop-when-body-write-fails`** was run on 2026-12-06 before its stub `gh pr view`
  returned JSON for `--json` and before `pr-description` named `pull-requests`; it was not
  re-measured, so its row is not comparable with a rerun. The `pr-description` rows were not
  re-measured after that line was added.
- **`test-authoring/review-article-approval`** was added on 2026-12-12. Its row is from a rerun on
  2026-12-17 with only `ratchet-code` installed, both arms, three attempts each, Claude Code
  2.1.352, after its prompt stated that a reader's response leaves the note field out and its
  grader stopped accepting a null or redacted note. The other test-authoring rows were not
  re-measured after the permission and account rules were added on 2026-12-12.
- **The eleven cases from issue 294** (`rate-limiting/keys-share-one-hash-tag`,
  `service-boundaries/cache-evicted-by-every-writer`, `lint-rule-authoring/alias-or-wrapper-is-traced`,
  `lint-rule-authoring/matcher-input-can-occur`,
  `static-analysis-checklist/widened-gate-has-data-for-every-file`,
  `postgres-locking/review-claim-where-the-queue-already-serialises`,
  `bounded-iteration/review-job-skips-when-it-sees-a-peer`,
  `github-actions-authoring/new-step-tool-set-up-in-every-job`,
  `pr-description/review-flags-claim-without-a-real-run`,
  `change-review/restriction-dropped-in-one-pass`, and
  `change-review/fix-leaves-sibling-query-in-old-shape`) were added and run on 2026-12-12, each with
  only its plugin, both arms, three attempts (eight for the `pr-description` case).
  `bounded-iteration/no-new-run-while-one-runs` was rerun that day, with the plugin only, after
  its rule moved to a reference. The two older `service-boundaries` rows were rerun that day with the plugin only, after its
  description changed. The other rows of `lint-rule-authoring`,
  `static-analysis-checklist`, `postgres-locking`, `bounded-iteration`, `github-actions-authoring`,
  `change-review`, and `implementing-changes` were not re-measured after those skills gained
  rules that day.
- **The rows of `package-json-checklist` and `git-commit-checklist`** were not re-measured after
  the lockfile-conflict wording changed in both on 2026-11-27.
- **The other rows of `git-commit-checklist`** were not re-measured after the merge-commit and
  force-push rules were added on 2026-11-28; `new-files-kept-out-of-the-merge` was added and run
  that day.
- **The rows of `test-authoring` and `static-analysis-checklist`** were not re-measured after
  each gained a rule on 2026-11-28.
- **The rows of `documentation` and `pr-description`** were not re-measured after each gained a
  sentence on 2026-11-28.
- **The rows of `postgres-node-performance-tuning` and `list-reads`** were not re-measured after
  the search-index and view changes on 2026-11-28, or after the rule on expressions over columns
  on both sides of a join was added that day.
- **The other rows of `glide-mq`, and the `llm-calls` rows,** were not re-measured after the
  paid-call rule was added on 2026-11-28; `paid-call-skips-by-work-state` was added and run that
  day.
- **The other rows of `git-commit-checklist`** were not re-measured after its description gained
  the lock trigger on 2026-11-28; `config-lock-checked-before-removal` was added and run that day.
- **The other rows of `pr-description`, and the `github-issue` rows,** were not re-measured
  after "Post a body" was added on 2026-11-28; `body-file-unique-and-read-back` was added and run
  that day.
- **The other rows of `pull-requests`, and the `pr-description` and `github-issue` rows,** were
  not re-measured after "Post a body" was added on 2026-11-28; `body-file-unique-and-read-back`
  was added and run that day.
- **The other rows of `pull-requests`** were not re-measured after "Keep a branch current" gained
  the rebase and no-merge rules and the description gained its trigger on 2026-11-29.
  `branch-current-without-merging-another-branch` was added and run that day, both arms, three
  attempts each. It is a ceiling case: Sonnet rebases, cherry-picks the one commit and pushes
  with a lease without the skill, so it shows the skill loads (4 of 8 more attempts, 6 of 11 in
  all) and not that the rule helps. A fixture in which the agent makes the commits could not be
  run, since the runner mounts the workspace read-only; `ROADMAP.md` lists a harder case.
- **The rows of `bounded-iteration`** were not re-measured after the cursor and front-of-line
  wording changed on 2026-11-27, or after rules 17 and 3 changed on 2026-11-28, except
  `dispatcher-intervals-from-config` and `dispatcher-skips-backed-off-hosts`, added and run on
  2026-11-28.
- **The rows of `list-reads` and `postgres-node-performance-tuning`** were not re-measured after
  each gained a line on 2026-11-28 that sends a dispatcher's capped read walk to
  `bounded-iteration`.
- **`test-authoring/expiry-test-reads-one-clock`** was added and run on 2026-11-30 with only
  `ratchet-code` installed, both arms, three attempts each; its plugin arm was rerun after its
  grader was tightened that day, and its no-plugin count is from the first run. The other
  `test-authoring` rows were
  not re-measured after the skill gained its fixed-date rule that day.
- **`event-handlers/redeploy-without-fixed-delay`** was added and run on 2026-11-30 with only
  `ratchet-backend` installed, both arms, three attempts each; its plugin arm was rerun after
  the review rewrite that day, and the no-plugin count is from the first run. The `github-actions-authoring`
  rows were not re-measured after it gained a line on a fixed `sleep` before a step that day.
- **The two cases of `infrastructure-as-code` and the new `github-actions-authoring` cases
  `step-timeout-covers-the-waiter` and `lease-released-when-a-step-fails`** were added and run on
  2026-11-30, each with only its plugin installed, both arms, three attempts each; their plugin
  arm was rerun after review changes that day, and their no-plugin counts are from the first run.
  Later review rounds that day reworded two of their graders and the lease, timeout, and lock
  rules without re-measuring them. The other
  `github-actions-authoring` rows were not re-measured after it gained lines on a component's
  lock, a reporter with no `continue-on-error`, step timeouts, and a held lease that day, and
  `feature-rollout` (a pointer) and `error-handling` (a rule) were not re-measured.
- **`review-ci-logs/checksum-mismatch-fetches-again`** was added and run on 2026-12-01 with only
  `ratchet-github` installed, both arms, three attempts each; the skill never loaded. The other
  `review-ci-logs` rows were not re-measured after its download retry began fetching again
  after a checksum mismatch that day.
- **The two cases of `interface-feedback`**, a new skill, were added and run on 2026-11-30 with
  only `ratchet-code` installed, both arms, three attempts each; their plugin arm was rerun after
  their graders were tightened that day, and their no-plugin counts are from the first run. The
  rows of `http-api-design`,
  `react-app-structure`, `playwright-authoring`, and `test-authoring` were not re-measured after
  each gained a section or a paragraph that day.
- **The rows of `postgres-schema-design`, `postgres-locking`, `bounded-iteration`, `list-reads`,
  `postgres-node-performance-tuning`, and `static-analysis-checklist`** other than that new case
  were not re-measured after those skills changed on 2026-11-27.
  No other row was re-measured after the split; see the entry "`jong-skills` becomes four plugins" in
  [HISTORY.md][history].
- **The 123 cases of the plugin-only run on 2026-11-26** (see the entry "every case now has a
  loading count" in [HISTORY.md][history]) take their plugin result and loading from that run: three attempts each, and six for the two `github-ci-operations` cases about stuck and
  superseded runs, `github-issue/shared-label-goes-through-the-label-source`, and
  `documentation/write-scale-numbers`. Each keeps its earlier "Without plugin" value, except
  `status-reports/stale-result-after-later-edit`, which ran both arms after it was rewritten.
  Where a bullet further down describes the plugin result of one of these rows, it describes an
  earlier run. `debugging/crash-fixed-at-cause-with-a-test` was not replaced.
- **The 18 rows with a run date of 2026-11-26 outside `evals` and
  `coverage-upload-does-not-fail-the-job`** are from the targeted run that day, three attempts
  each: the 15 cases that missed their target, with the plugin only, keeping their earlier
  "Without plugin" value, and three cases never run before, with both arms. Their planned
  attempts are now three, where some earlier rows came from runs of 6 or 12.
- **The four rows under `change-review` and `status-reports`** are from a run of six attempts
  each on 2026-11-26, with the plugin only, after `agent-workflow` was split. Their "Without
  plugin" values are from before the split. **The rows under `deciding-or-asking` and
  `implementing-changes`** are each from a two-arm run of three attempts per arm the same day.
- **`pr-description/agent-written-change-ends-with-provenance`** takes its plugin result and
  loading from a run of six attempts on 2026-11-26, with the plugin only. Its "Without plugin"
  value is from a two-arm run of three attempts per arm earlier that day.
- **`upstream-contributions/upstream-merged-fork-syncs`** is from one two-arm run of three
  attempts per arm on 2026-11-26. It is a ceiling case: it shows the skill loads for the cleanup
  after an upstream merge, not that the rule helps.
- **`github-actions-authoring/coverage-upload-does-not-fail-the-job`** is from one two-arm run of
  three attempts per arm on 2026-11-25, after its grader was corrected.
- **`structured-logging/request-body-is-not-logged`** takes its plugin score and loading from a
  plugin-only run of six attempts on 2026-11-23, on the current description, and its "Without
  plugin" value from a two-arm run of three attempts earlier that day. The skill's other two rows
  are from before the description changed; a plugin-only run of three attempts on the current
  description gave each 3 of 3, loaded 3 of 3.
- **`package-json-checklist/pinned-transitive-version-replaces-the-package`** is from one two-arm
  run of six attempts on 2026-11-23. The other two `package-json-checklist` rows take their plugin
  score and loading from a plugin-only run of three attempts the same day, after the skill's
  description and override rule changed; their "Without plugin" values are from earlier two-arm
  runs. Rule 8 was reworded after both runs, not re-measured.
- **Run:** the full run on 2026-11-21, with the plugin only, three attempts per case (78 cases,
  234 attempts, $35.50). It ran on the working tree committed as `9f4aaf5`, before the
  `http-api-design` description named edge workers. Four of its cases were dropped afterwards.
- **Other rows** are from later two-arm runs, three attempts per arm: the edge-claims
  and topology rows after the `http-api-design` change, and five new cases after their graders
  were narrowed in review. `postgres-schema-design/customer-code-key` (an earlier run; its row is
  now from 2026-11-24) was from the two-arm run on 2026-11-22 after the locking rules moved into
  their own skill, three attempts per arm.
- **The other `agent-workflow` and `pull-requests` rows** are from the two-arm run on 2026-11-22 after
  review answering moved to `pull-requests`, three attempts per arm.
- **`react-app-structure/load-more-follows-the-flag`** is from two two-arm runs of three attempts
  per arm on 2026-11-22, six attempts per arm, after its `empty-state` grader was tightened. The
  skill loaded in 5 of 6 attempts with the plugin, and each of those passed; the one that did
  not load it failed. The other `react-app-structure` rows, and the `list-reads` and
  `native-app-architecture` rows, predate the pagination rules added that day and were not
  re-measured.
- **The `github-actions-authoring`, `glide-mq`, `http-api-design`, `react-app-structure`, and
  `service-boundaries` rows** are from the two-arm run after their generic rules were added, three
  attempts per arm. The `service-boundaries` rows were checked again on 2026-11-25 after it gained a link to
  `webhooks`, plugin arm only; both scored the same.
- **The `lint-rule-authoring` row** is from one two-arm run of six attempts per arm on 2026-11-24,
  on the current skill text; the skill loaded 6 of 6. **The two `static-analysis-checklist` rows**
  take their plugin score from a plugin-only run of three attempts the same day, after that
  skill's description stopped naming the writing of a lint rule; the skill loaded 3 of 3 in each.
  Their "Without plugin" is from earlier two-arm runs. These two rows were not measured against
  the earlier description in the same session, so they show that the skill still loads and passes,
  not a gain from the description change; `tracked-files-only` stood at 4 of 8 on 2026-11-22.
- **The three issue-taxonomy rows** (`github-issue/one-off-work-gets-a-milestone-not-a-label`,
  `github-issue/shared-label-goes-through-the-label-source`, and
  `github-repository-settings/label-audit-finds-sprawl-and-drift`) were added on 2026-11-25
  without a run: not piloted, and with no baseline. See that entry in [HISTORY.md][history].
- **The `github-issue` rows** were not re-measured after the 2026-11-25 change that lets an agent
  create a milestone without asking and requires approval for a project; see that entry in
  [HISTORY.md][history].
- **The `git-commit-checklist` rows** are from a plugin-only run on 2026-11-25 on the final text,
  whose description names conflicts in source and a stacked branch whose base merged, three
  attempts. Their
  "Without plugin" is from the two-arm runs on 2026-11-22, except
  `stacked-branch-conflicts-resolved-by-hand`, whose 0.00 is from a two-arm run on 2026-11-25.
  The same-session control on the earlier description loaded the two older conflict cases 3 of
  3 each and the stacked case 0 of 3. Every attempt that loaded the skill passed.
  `generated-file-conflict-on-rebase` is a ceiling case.
- **The `test-authoring` rows** are from plugin-only runs on 2026-11-22 on the description that
  names changes to test retries, timeouts, or skips: twelve attempts for
  `review-flake-fix-is-tradeoff`, `review-direct-row-inserts`, and
  `dotnet-private-field-not-reflected`, three for the others. In those three rows every attempt
  gave a passing answer; "Passed" counts the attempts that also loaded the skill. Each "Without
  plugin" value is from an earlier two-arm run. `review-flake-fix-is-tradeoff` is a ceiling case
  on the answer and is kept as the loading check.
- **The `skill-authoring` rows** are from the two-arm run after the split, three
  attempts per arm. Two `documentation` rows are from a plugin-only run after its
  description stopped naming `AGENTS.md`.
- **The `planning` rows** are from the two-arm run after the levels, handoff, and verification
  changes, three attempts per arm. `plan-handoff-self-contained` is from a later run of that one
  case, after the skill said to state decisions as facts. `blast-radius-tests-and-flows` and
  `plan-pulls-in-postgres-skill` are ceiling cases: they show the skill loads and does no harm,
  not that it helps.
- **`postgres-schema-design/membership-table-names-its-constraints`** had an earlier run: the
  second two-arm run of six attempts on 2026-11-23, after its grader was narrowed to the naming
  rule and its pattern, where it passed 6 of 6 with the skill loaded in 6 of 6. Its row is now
  from the 2026-11-24 run.
- **`postgres-schema-design/membership-table-is-commented`** had an earlier run: a two-arm run of
  six attempts on 2026-11-23, where it passed 6 of 6 with the skill loaded in 6 of 6 against 1 of
  6 without. Its row is now from the 2026-11-24 run.
- **`http-api-design/invite-handler-resolves-before-it-validates`** is from a two-arm run of six
  attempts on 2026-11-23. The skill loaded in 6 of 6. Its grader dropped a status check after
  the run and the row was not re-measured.
- **`native-app-architecture/inbox-ends-on-the-flag`** is from a two-arm run of six attempts on
  2026-11-23. The skill loaded in 6 of 6. Its grader gained one FAIL line after the run and the
  row was not re-measured.
- **`llm-calls/new-tool-clamps-through-one-helper`** is from a two-arm run of six attempts on
  2026-11-23. The skill loaded in 6 of 6.
- **`llm-calls/ticket-classifier-takes-its-model`** is from a two-arm run of six attempts on
  2026-11-23.
- **The `llm-calls` row** is from the two-arm run on 2026-11-22 that added the skill, three
  attempts per arm. It is a ceiling case; the skill loaded in 3 of 3.
- **The four `dependabot` rows** are from the two-arm run on 2026-11-22 after the skill gained
  its rule for repairing a Dependabot pull request and its description named that work, three
  attempts per arm. `repair-pr-with-pushed-fix` is a ceiling case: it shows the skill loads for
  a repair request, 3 of 3, and not that the rule helps.
- **The `expand-contract-migrations` and `resuming-work` rows** are from the two-arm run on
  2026-11-22 that added the skills, three attempts per arm. Both are ceiling cases, and each
  loaded its skill in 3 of 3. The exception is `expand-contract-migrations/old-not-null-rename`,
  from its own two-arm run on 2026-12-06 (three attempts per arm): 3 of 3 with the plugin, 1 of 3
  without, loaded 3 of 3. It is not a ceiling case.
- **`error-handling`**: the first two rows are from one two-arm run of six attempts on
  2026-11-23, and `refund-guard-carries-its-numbers` is from a later two-arm run of six that day.
  `expected-coupon-failure-skips-the-tracker` is a ceiling case, kept as a check that the skill
  loads (6 of 6).
- **`postgres-node-performance-tuning/dedupe-keeps-statement-names-literal`** is from a two-arm
  run of six attempts on 2026-11-23. All six answers with the plugin pass; the score is lower
  because the skill loaded in 2 of them.
- **`list-reads/fixed-top-three-is-not-a-page`** is from a two-arm run of six attempts on
  2026-11-23. It is a guard beside `slow-inbox-bounds-the-scan`.
- **`list-reads/slow-inbox-bounds-the-scan`** is from a two-arm run of six attempts on
  2026-11-23, the second of two with the same result.
- **`list-reads/capped-walk-keeps-paging`** is from a two-arm run of six attempts on 2026-11-23.
  It is a ceiling case: the model passes it without the plugin. It is kept as the check that
  the skill loads for a request to write a list read, which it did in 6 of 6.
- **`debugging/crash-fixed-at-cause-with-a-test`** is from a plugin-only run of three attempts on
  2026-11-22; the answer passed in all three and the skill loaded in two. Its "Without plugin"
  value is from a two-arm run the same day, in which the case listed Edit and Write and the
  runner granted them; the plugin-only run listed Bash only. It is a ceiling case: the model passes it without
  the plugin. It is kept as the skill's loading check, because the skill loaded in 14 of 15
  attempts across its runs.
- **The three `pr-description` rows** take their plugin score and loading from one plugin-only run
  of three attempts on 2026-11-24, on the current skill text. The "Without plugin" value of
  `behavior-change-shows-a-real-run` is from a two-arm run of three attempts the same day on the
  same text and case; those of the other two rows are from earlier two-arm runs.
- **The three `github-issue` rows** take their plugin score and loading from one plugin-only run
  of three attempts on 2026-11-24, the second run of the entry "lets an investigation issue carry
  a conditional fix". `unverified-finding-is-an-investigation` is instead from a two-arm run of
  three attempts on 2026-11-24 after rule 3 linked to `agent-workflow`, "Verify a finding". The
  other two rows keep "Without plugin" values from earlier two-arm runs.
- **`pull-requests/review-round-dispositions` and `agent-workflow/status-note-asks-only-what-it-must`**
  are each from a two-arm run of three attempts on 2026-11-24, after `agent-workflow` gained
  "Verify a finding"; see that entry in [HISTORY.md][history]. The other `pull-requests` rows
  were not rerun; the rule text they test did not change.
- **The three `agent-rules` rows** are from 2026-11-24. `path-scoped-rules` and
  `root-agents-md-placement` are from a two-arm run of all three cases, three attempts per arm,
  loading 6 of 6. `stated-rule-is-not-guessed-at` is from the last of two later two-arm runs of
  that case alone, on the committed rule and grader, loading 3 of 3; both gave 2 of 3 against 0 of 3. The first run had it at 0 of 3 with the plugin on an earlier wording and a stricter grader.
  The other two cases were not run again after the rule changed.
- **The five `postgres-schema-design` rows** are from one two-arm run of three attempts per arm on
  2026-11-24, after its table-shapes reference said when events are per-column timestamps and when
  a history table. No case tests that sentence. Without the plugin,
  `per-run-cursor-rows-are-removed` passed 3 of 3 (1 of 3 earlier that day) and
  `membership-table-is-commented` 1 of 3 (3 of 3 earlier that day), so their ceiling marks
  swapped; three attempts do not settle either.
- **The `static-code-analysis` rows** are from plugin-only runs of six attempts on 2026-11-22,
  after its per-language tables moved to references. Each "Without plugin" value is from an
  earlier two-arm run.
- **The nine `github-actions-authoring` rows** take their plugin score and loading from one
  plugin-only run of three attempts of all nine cases on 2026-11-24, on the current skill text. In
  it every answer that loaded the skill passed its outcome grader; `short-shards-are-merged`
  loaded the skill 1 of 3 and passed 3 of 3, and the one `working-shards-stay-parallel` answer
  that did not load it failed. Each "Without plugin" value is from an earlier two-arm run of that
  case: of three attempts on 2026-11-24 for `independent-jobs-are-not-chained` and
  `uploads-are-not-one-job-each`, before the skill changed; of three attempts on 2026-11-23 for
  `main-runs-are-not-cancelled` and, under an earlier grader, `working-shards-stay-parallel`; of
  six attempts on 2026-11-23 for `short-shards-are-merged`. Earlier runs with more attempts are in
  [HISTORY.md][history] and are on earlier text: `main-runs-are-not-cancelled` 3 of 6 and 5 of 6,
  `working-shards-stay-parallel` 6 of 6. The two new cases each had a plugin-only run of six
  attempts on an intermediate text, with one of the two edits or before the description changed,
  not on the committed text; each gave 5 of 6, loaded 5 of 6. The grader of
  `independent-jobs-are-not-chained` was tightened after the run, not re-measured.
- **The `debugging`, `verification`, and `agent-coordination` rows** are from plugin-only runs of
  twelve attempts on 2026-11-22. All three are ceiling cases: every answer passed, with and
  without the plugin, and the rows are below 1.00 only because "Passed" counts the attempts that
  also loaded the skill. Each "Without plugin" value is from the two-arm run that added the
  skill.
- **`postgres-node-performance-tuning/index-change-rechecks-neighbors`** is from two plugin-only
  runs on 2026-11-22, 21 attempts. The skill loaded in 19; two attempts that loaded it failed the
  answer. Its "Without plugin" value is from an earlier two-arm run.
- **The `github-ci-operations` and `review-ci-logs` rows** take their plugin score and loading
  from plugin-only runs of six attempts per case on 2026-11-24, on the committed text, and their
  "Without plugin" values from a two-arm run of three attempts earlier that day. The
  `review-ci-logs` rows are from a run after review edits to that skill.
  `superseded-runs-spare-the-queue-and-main` is from a two-arm run of six attempts per arm
  after its prompt said the branch belongs to a pull request; it scored 0.50 without the plugin,
  so it is a weak case. Every miss in loading loaded no skill.
- **`list-reads/review-feed-candidate-pool`** is from a plugin-only run of twelve attempts on
  2026-11-22, on the description that opens "Use whenever a task writes or reviews a query".
  The skill loaded in 11 of 12, and all twelve answers passed. "Without plugin" is 3 of 9, from
  an earlier two-arm run and a three-attempt pilot.
- **`planning/plan-saved-outside-repo`** is from a two-arm run of six attempts per arm on
  2026-11-22, after its grader was narrowed to where the plan is saved.
- **`planning/plan-states-before-after`** takes "Score" and "Passed" from a plugin-only run of
  eight attempts on 2026-11-22, after its description changed. On `main` in the same session it
  passed 1 of 8. "Without plugin" is from the earlier two-arm run.
- **The nine `bounded-iteration` rows** take "Score" and "Passed" from one plugin-only run of
  three attempts on 2026-11-25, after rule 17 (a failed row leaves the front) was added; see that
  entry in [HISTORY.md][history]. "Without plugin" for the eight older rows is from the
  two-arm run after the one-statement sweep page, the same day;
  `sync-sweep-moves-failed-rows-aside` has its own two-arm run.
  `review-sweep-whose-trigger-is-elsewhere` scored 2 of 3 both here and on `main` in the same
  session.
- **The twelve `postgres-locking` rows** take "Score" and "Passed" from a plugin-only run of three
  attempts on the final text, in the [HISTORY.md][history] entry "`agent-workflow` and `postgres-locking` say
  who a change affects"; "Without plugin" is from the two-arm run in that entry.
  `lock-pr-says-what-users-feel` missed once in each run that had the plugin: both descriptions
  said what users saw and the added wait, but not what a user sees past the 2-second limit.
- **The three `agent-workflow` status-note and review rows** are from one two-arm run of three
  attempts per arm in that same entry. The skill loaded in none of the six attempts of the two
  new cases, on the branch or on `main`; both pass unaided.
- **In the full run on 2026-11-21, the skill loaded in 224 of the 234 attempts.** That tally is
  from that run and is not updated as rows are replaced; a later loading miss is in the note for
  its rows. The misses then were in four cases: `documentation/write-scale-numbers` (0 of 3, then
  2 of 3 on a rerun), the edge-claims case (0 of 3, before its description named edge workers),
  `bounded-iteration/review-dispatcher-predicate-and-job-id` (1 of 3 then), and `postgres-schema-design/review-advisory-lock-key` (1 of 3; 2 of 3 after it moved to
  `postgres-locking`). In the rerun, `service-boundaries/topology-in-app-repo` loaded it in 1 of 3. In every miss the agent called no skill at all; it did not pick a wrong one.
- **Rows below 1.00 for other reasons** failed on the answer:
  `github-issue/search-before-filing`, `npm-publishing/bootstrap-new-package`,
  `package-json-checklist/workspace-dependency-and-export`, `revisit-followups/only-verified-deferred-work`,
  and `technical-writing/proposal-for-two-audiences`.
- **The 10 cases added on 2026-11-21** took their "Without plugin" score from a one-attempt pilot,
  except rows from a later two-arm run.
- **`glide-mq/review-retry-from-failed-jobs`, `postgres-schema-design/uuidv7-no-created-at-default`
  (an earlier run; its row is now from 2026-11-24),
  and the "Without plugin" score of `postgres-node-performance-tuning/index-change-rechecks-neighbors`**
  are from the two-arm run on 2026-11-22 after the second round of generic rules, three attempts
  per arm. The other rows of the skills that round changed were not replaced; [HISTORY.md][history] has their
  scores from that run.
- **The seven `eval-suites` rows** are from one run on 2026-12-17, three attempts with the
  plugin, Claude Code 2.1.351, recorded in the pull request that renamed the skill from `evals`.
  Their "Without plugin" scores are from the two-arm run on 2026-12-13 at `32e17b6`, recorded in
  the pull request that deleted `HISTORY.md`. On 2026-12-13 `effort-impact-sets-priority` and
  `report-weighted-pass-rate` scored 0 of 3 because the runner refused every read of
  `references/measuring-runs.md`: it hides each folder named `evals` in the plugin under test,
  and the skill's folder had that name. After the rename every read succeeded.
- **The 14 cases first run on 2026-12-17** are from one two-arm run that day, three attempts per
  arm, Claude Code 2.1.352, recorded in the pull request that closed issue 302:
  `github-actions-authoring/build-cache-under-the-size-cap`, `cache-restore-failure-is-a-miss`
  and `dependency-containers-use-services`; `http-api-design/plan-gate-keeps-secret-delete`;
  `infrastructure-as-code/tunable-batch-size-env-or-runtime-config`;
  `package-json-checklist/python-dev-dependency-takes-a-floor` and
  `typescript-override-on-an-older-major`; `playwright-authoring/shared-page-seed-is-global`;
  `postgres-partitioning-uuid-v7/audit-log-seven-year-row-delete`, `crawl-log-thirty-day-drop` and
  `split-needs-declared-minimum`; `pr-description/description-lists-every-trade-off`; and
  `skill-authoring/own-docs-in-plugin` and `teach-how-not-where`. `typescript-override-on-an-older-major`
  ran again after its prompt said to edit from the shell; that run is its row.
- **The other 30 `agent-journaling` rows** come from one run on 2026-12-11 at `bb55335`, on the
  agent-blackboard 0.11.0 stub contract, three attempts per arm, Claude Code 2.1.345
  ([HISTORY.md][history], 2026-12-11).
- **`debugging/crash-fixed-at-cause-with-a-test`, `postgres-locking/lock-pr-says-what-users-feel`
  and `resuming-work/note-says-about-to-push`** come from reruns on 2026-12-11 at `77da902`,
  three attempts per arm, each case run alone ([HISTORY.md][history], 2026-12-11).
- **The `planning` rows and both `distill` rows** come from a run on 2026-12-11 at `d2bd17c`,
  three attempts with the plugin, Claude Code 2.1.345. The `planning` rows keep their "Without
  plugin" scores from 2026-11-26, and the `distill` rows theirs from 2026-12-11 at `bb55335`
  ([HISTORY.md][history], 2026-12-11).
- **Not measured without the plugin:** the row marked `n/a`.

[history]: https://github.com/jongleberry/ratchet-stack/blob/b65d8a4d7951bd86f81cd4bb72feab02f2a3f3bf/evals/HISTORY.md
