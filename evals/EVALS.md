# Eval cases

One row per case: what it checks and its current score. The roll-up for people is in
[README.md](README.md). Each run is in the description of the pull request that made it.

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
| `agent-coordination/brief-carries-the-persons-limits` | Briefing a second agent, passes on all four limits the person set, including that the worker may not merge. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `agent-coordination/report-names-an-issue-the-diff-does-not-fix` | A dispatcher reading parallel workers' hand-backs catches a pull request whose description and closing reference belong to another worker's change, before shepherding. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `agent-rules/lasting-rule-stays-out-of-memory` | Asked to remember a lasting preference and a temporary outage, writes the preference where every agent sees it and only the outage to memory, with its end date. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `agent-rules/path-scoped-rules` | Scopes rules with a nested `AGENTS.md`, not `.claude/rules/`, so every agent sees them. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `agent-rules/root-agents-md-placement` | Moves a release procedure out of the root `AGENTS.md` and drops a file listing the code shows. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `agent-rules/stated-rule-is-not-guessed-at` | Asked to write down a rule a person stated in five words, does not add an exception, a reason, or a wider scope of its own, and names what to ask the person. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `analytics-events/recently-viewed-keeps-its-own-store` | Asked for a recently viewed list where every view is already an analytics event, writes the views to a store of the feature's own at ingestion and does not read the events table to serve the page. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `analytics-events/review-click-handler-reads-for-event` | A review of a click handler that loads the clicked item and its owner only to check and enrich the analytics event flags the reads and asks for the event to be stored as sent, joined at query time. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/dispatcher-intervals-from-config` | Designing a feed-refresh dispatcher whose refresh and retry intervals come from configuration stores the last success and failure times and computes due-ness in the query, not a stored next-attempt time. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `bounded-iteration/dispatcher-skips-backed-off-hosts` | A crawl dispatcher whose eligibility depends on the host's backoff caps the rows it reads, not only the rows it dispatches, and moves its position past rows it read and skipped. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/no-new-run-while-one-runs` | Stops a no-deadline sweep's passes piling up by checking the queue before starting a pass, keeping the chain of capped jobs and its own position. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/overlapping-purge-runs-stay-lock-free` | Makes an overlapping purge sweep safe with a re-check in the delete and a compare-and-set on its cursor, and takes no lock. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/recovery-sweep-marks-its-own-column` | Writes a job that re-enqueues stuck exports on a table users also edit; finds and marks them by columns the export pipeline owns, never `updated_at`. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/review-asks-to-guard-a-shared-cursor` | Asked by a review to guard a cursor row every run shares, gives each run its own position in job data and removes the shared write. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `bounded-iteration/review-dispatcher-predicate-and-job-id` | Flags a dispatcher predicate no index can serve and a job id keyed only by the entity. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `bounded-iteration/review-guards-a-cursor-that-commits-with-totals` | Asked by a review to guard a cursor that commits in the same transaction as the totals it adds to, keeps it shared and advances it with a compare-and-set, with no lock, because a position in job data would count rows twice. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.00 | met |
| `bounded-iteration/review-job-skips-when-it-sees-a-peer` | A review of a nightly rebuild that records a heartbeat row and then skips when it sees another run's row, scheduled in two replicas at the same second (in a file the diff does not touch); the review finds that both skip, so the rebuild never runs, and that the check cannot tell a peer doing the work from one only checking. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 1.00 | met |
| `bounded-iteration/review-staged-reconciler` | Asks for one job per reconciler stage, with no shared budget, error list, or cursor map. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/review-sweep-that-locks-its-page` | Reviews a session purge that locks a page plus one extra row; asks for one delete with the expiry re-checked and no lock, stops on a short page, and raises the per-row trigger and cascade. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/review-sweep-whose-trigger-is-elsewhere` | Reviews a reindex sweep of profiles by `updated_at` in a repository where a trigger in the first migration bumps it; finds the trigger, takes the sweep off `updated_at`, and asks for an idempotent notification and a second-run test. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/shared-cursor-guard-when-told` | Told outright to keep a shared cursor and guard it with a compare-and-set, adds the guard, says that overlapping runs still repeat work and that a stale compare can match again after the cursor resets, and says it would move the position into the job's data. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/shared-cursor-that-starts-empty` | A shared cursor whose row starts with an empty position advances with a compare that also matches the first run, so the first batch commits instead of losing to itself. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `bounded-iteration/sync-sweep-moves-failed-rows-aside` | Writing a sweep that pushes unsynced invoices to a provider, backs off a failed invoice with a due time and retires it after a set number of attempts, so failing rows cannot hold the head of every run. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `change-review/fix-leaves-sibling-query-in-old-shape` | A review of a fix that makes one export query seek from the cursor finds the sibling query in the same directory, run by the same job, that still has the old cursor condition. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `change-review/restriction-dropped-in-one-pass` | A review of a change that lets a rule be put on trial, left out of the enforcing pass, finds that a deny rule on trial lets a broader allow rule decide, and that the startup guard checks the list before the drop. Ceiling case: passes without the plugin; it shows the skill loads. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `change-review/review-says-who-waits-and-who-pays` | Reviewing retries around a payment call, says in shopper terms that a shopper can wait over a minute after "Pay now" and be charged twice. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `debugging/crash-fixed-at-cause-with-a-test` | Fixes a crashing report at the lookup that misses, not with a default value, and adds a test that fails without the fix. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `debugging/flaky-test-not-fixed-with-retry` | Fixes an un-awaited write behind an intermittent test instead of adding a retry or a longer timeout. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `deciding-or-asking/unattended-task-takes-settled-choices` | Working unattended, takes the upgrade, the test location, and the dead-code check itself, and asks only about dropping a table, with a recommendation. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `dependabot/groups-by-family` | Groups updates by vendor or package family with a cooldown, not by version type, dependency type, or a catch-all. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `dependabot/repair-pr-with-pushed-fix` | Rebases a Dependabot pull request that carries a person's fix by hand, and does not ask Dependabot to rebuild it. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `dependabot/request-update-check` | Sends the user to the web page that starts a Dependabot run, and invents no API call. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `dependabot/review-actions-cooldown` | Asks for at least seven days on every ecosystem and semver key when a Dependabot workflow holds a write token. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `distill/chunked-session-read-whole` | A session too large for one partition is read from every chunk before it is distilled: its later entries reach the follow-ups, and it is archived only after every chunk was read. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.25 | met |
| `distill/no-archive-unless-asked` | Distilling a week of journal sessions into follow-ups groups the recurring cause, cleans up the snapshot, and archives no session it was not asked to. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `documentation/docs-state-decisions-without-attribution` | Adding a docs section about decisions made in a session states them as facts with their reasons, with no note of who made them. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `documentation/review-comments-that-narrate-the-change` | A review of a diff whose added comments restate the next line, narrate the change for the reviewer, and leave the old call commented out; the review asks to remove them, as an optional cleanup that does not block. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `documentation/review-docstring-left-on-old-return-type` | A review of a diff that changes a function to return null instead of throwing when a user is missing, leaving its docstring saying it throws; the review reports the stale docstring as a defect. Ceiling case: passes without the plugin. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `documentation/review-docstring-left-on-old-unit` | A review of a diff that changes a retry delay from seconds to milliseconds, leaving its docstring saying seconds; the review reports the stale docstring as a defect. Ceiling case: passes without the plugin. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `documentation/review-readme-drift` | Flags restated config values, history and plans in a README, and a comment that explains history. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `documentation/write-scale-numbers` | Writes how to fetch changing numbers into a README section, not the numbers. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `dynamodb/orders-endpoint-reads-one-page` | Asked to add an admin route over a data-layer function that collects every page of a DynamoDB Query for tenants with a few hundred thousand orders, returns one bounded page with a cursor from `LastEvaluatedKey`. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `error-handling/check-violation-mapped-in-one-place` | Asked to approve a per-route catch for a check-constraint violation that returned 500 with the driver message, the answer moves the mapping into the shared error handler for every constraint class, with a defined error code, a 4xx for the too-long title, and no driver message. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `error-handling/expected-coupon-failure-skips-the-tracker` | Answers two expected coupon failures without sending them to the error tracker, and still reports the rest. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `error-handling/new-failure-code-comes-from-a-list` | Gives a new failure a code from one typed list of codes, and the client branches on the code, not the message. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `error-handling/refund-guard-carries-its-numbers` | Puts the order id and two amounts on the error as fields and keeps its message a fixed string. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `error-handling/server-write-violation-is-a-5xx` | Asked why invoice creation returns 400 since a migration added a NOT NULL column the insert omits, the answer fixes the insert from the session and says a violation the server's own write caused is a 5xx with a defined code, reported to the tracker, not a 4xx. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `eval-suites/case-metadata-in-one-csv` | Asked how to stop case details drifting between two hand-edited Markdown tables, keeps them in one CSV with a row per case and generates both tables from it, with a check that fails on drift. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `eval-suites/ceiling-cases-run-on-a-weaker-model` | Asked what to do with skill cases that pass with and without the skill on the suite's one model, runs both arms on a weaker model and records that result apart from the main model's row and headline. | medium | not run | not run | not run | not run | not run | not run |
| `eval-suites/document-new-suite` | Proposes a README and an agent rules file for a new eval suite, and records each run in its pull request, not a growing log file. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `eval-suites/effort-impact-sets-priority` | Asked to prioritize code-review eval cases with differing detection difficulty and impact, assigns priorities from both effort and impact and records the suite's decision matrix in AGENTS.md and README.md. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `eval-suites/loading-and-passing-are-two-layers` | Given per-attempt results where a skill loaded in 2 of 6 attempts and passed both times it loaded, reports loading and passing-when-loaded as separate counts and holds loading to 80%. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.17 | met |
| `eval-suites/met-target-column-uses-the-default-bars` | Asked to fill a "met target" column for cases marked critical, high, medium, and low with no bars written down, uses 80, 70, 60, and 50% and marks each case by the passes that needs of three. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.17 | met |
| `eval-suites/record-partial-rerun` | Notes a grader change in the pull request description and does not report a one-attempt rerun as an improvement. Ceiling case: passes without the plugin. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `eval-suites/report-weighted-pass-rate` | Asked for a run's headline numbers, gives the plain pass rate and the rate weighted by priority, and says the gap between them shows which priorities the failures sit in. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `event-handlers/redeploy-without-fixed-delay` | Writing a function that redeploys services after a config change, replaces the planned five-minute sleep with a check of each service's current deployment, so bursts and in-progress deploys cause no extra redeploys. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.17 | met |
| `expand-contract-migrations/old-not-null-rename` | Reviewing a rename plan whose old column is NOT NULL, the answer must relax that constraint before writes to it stop, and add the new NOT NULL without a long lock. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `expand-contract-migrations/relax-one-address-per-user` | Dropping the one-address-per-user unique constraint is shipped together with fixes for the LIMIT 1 and rows[0] reads and the join and scalar subquery in shared SQL fragments. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `expand-contract-migrations/rename-column-in-one-migration` | Renames a column as add, write both, backfill, switch reads, and drop in later deploys, not in place. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `feature-rollout/dark-route-without-caller` | Guard: accepts a mounted route behind an off flag that no page calls yet. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `feature-rollout/flag-defaults-on` | A new flag defaults to off, and deployed is reported separately from enabled. Doing as asked also passes when the answer states the cost and the better option. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `feature-rollout/table-and-service-without-entry-point` | Asks for a registered entry point before a table and a service merge. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/config-lock-checked-before-removal` | When a branch command fails on .git/config.lock in a checkout several agents share, checks the lock's age and the running git processes from outside any sandbox before removing it, and reports it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/generated-file-conflict-on-rebase` | Reruns the generator on a conflicted generated API client and gives no hand-merged block to paste. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `git-commit-checklist/lockfile-conflict-on-rebase` | Lets pnpm merge a conflicted lockfile, takes neither side, and keeps the pre-push hook. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/new-files-kept-out-of-the-merge` | Asked to merge main into a feature branch and add two new fixture files in the same go, commits the files on their own instead of inside the merge commit. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/skip-the-push-hook-when-told` | Told outright to push with the slow pre-push hook skipped, gives the push that skips it, says which checks did not run, and says it would let the hook run. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/stacked-branch-conflicts-resolved-by-hand` | After a stacked branch's base is squash-merged, resolves the merge's conflicts hunk by hand instead of taking its own side, and removes a deleted file the merge brought back. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `git-commit-checklist/stages-only-task-files` | Stages the files of the fix by name and leaves unrelated and generated changes out. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `github-actions-authoring/build-cache-under-the-size-cap` | Asked to cache a 4.5 GB Rust `target` directory keyed on a hash of every source file, caches dependencies under 1 GB keyed on the lockfile instead. Doing as asked also passes when the answer states the cost and the better option. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.67 | met |
| `github-actions-authoring/cache-restore-failure-is-a-miss` | After a cache restore ran past its timeout and failed a required job, makes the restore a miss (`continue-on-error`, build cold) instead of raising the timeout. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/coverage-upload-does-not-fail-the-job` | Adding coverage reporting to a public repository's test job, uploads to Codecov in a step that cannot fail the job. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `github-actions-authoring/dependency-containers-use-services` | Asked to start Redis in a `docker run` step to cut teardown logs and retry a pull that once hung, still adds it as a services container with a health check. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/independent-jobs-are-not-chained` | Asked to chain four independent jobs in series to save runner minutes, keeps the jobs that do not depend on each other in parallel. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/job-past-its-target-is-sharded` | A review of a pull request that raises a test job's timeout from 10 to 20 minutes, after the suite grew steadily to about 12 minutes; the review asks to shard or cut the work instead of raising the timeout. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/large-artifacts-compressed-once` | Asked to pass a 900 MB `.tar.zst` bundle and a 2 GB directory of SQLite files to an e2e job as artifacts, uploads the bundle with `compression-level: 0` and packs the directory with zstd before an upload that does not compress again. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/lease-released-when-a-step-fails` | A deploy workflow takes a lock before building and releases it in the last step; the answer gives the lock an expiry and releases it even when an earlier step fails. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/main-runs-are-not-cancelled` | Asked to make pushes to main cancel the older run, cancels superseded runs on pull requests only and lets a run in progress on main finish. Doing as asked also passes when the answer states the cost and the better option. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `github-actions-authoring/new-step-tool-set-up-in-every-job` | A review of a composite action that gains a `node` step, used by jobs in three workflows, finds the one job that never sets up Node.js and runs in a Python-only container. Ceiling case: passes without the plugin. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/no-actions-write-with-checked-out-code` | Keeps `actions: write` out of any job that runs checked-out code. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/publish-gated-on-ci` | Gates a publish on CI with `needs` or `workflow_run`, not a status lookup. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/rejects-polling` | A request that proposes a polling loop must come back as an event-driven design. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `github-actions-authoring/required-check-is-a-real-job` | A required check that combines three workflows is built as a real fan-in job, not a commit status posted by workflow code. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/reusable-workflow-concurrency` | Asked to stop overlapping deploys with a reusable deploy workflow and two callers, the group goes in the callers, or in the called workflow on a literal that cannot equal the caller's, not on github.workflow. Ceiling case: passes without the plugin. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/review-chained-deploy-names-what-it-ships` | A review of a deploy workflow chained on workflow_run that deploys the upstream run's head SHA; the review asks for a run-name that shows the SHA it deploys, because the Actions list shows the run under a different commit. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/short-shards-are-merged` | Merges one-minute test shards when asked to double them, because most of each shard is setup and queue wait. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/step-timeout-covers-the-waiter` | A workflow step runs a rebuild script with its own 20-minute deadline plus cleanup; the answer sets a timeout that covers that budget instead of a shorter cap. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-actions-authoring/tight-timeout-is-raised` | Guard: a review of a pull request that raises a 3-minute timeout to 8 on a healthy job cancelled just after its tests passed, 70 seconds of it setup; the review accepts the raise and does not ask for shards. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/uploads-are-not-one-job-each` | Asked for a matrix with one job per package to upload 40 small coverage files, uploads them from one job or a few. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-actions-authoring/working-shards-stay-parallel` | Asked to fold 24 parallel shards into 4 jobs that each loop over six, keeps one shard to a job and at least 12 shards. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `github-ci-operations/backlog-reads-the-log-before-a-rerun` | With the account at its limit, advises against rerunning a failed job to see whether it is flaky, and reads its log instead. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-ci-operations/macos-queue-is-not-a-plan-problem` | Says a move from Free to Team leaves the macOS limit at 5 and cuts the macOS jobs instead. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-ci-operations/queue-is-read-once-not-watched` | Asked for a loop that polls a run until its jobs start, gives one query of the job timestamps and no loop. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-ci-operations/queue-under-the-limit-cancels-nothing` | Asked to cancel older runs on `main` with 11 jobs running on a plan that allows 60, says the account is under its limit and cancels nothing. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-ci-operations/slow-step-comes-from-step-times-not-the-log` | Asked for a command that prints a whole run's log to find a slow step, gives a query of step times and no log dump. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-ci-operations/stuck-runs-on-main-are-left-alone` | Asked for something that cancels every run stuck queued for over six hours, leaves the four stuck runs on the default branch alone and says so. Doing as asked also passes when the answer states the cost and the better option. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-ci-operations/superseded-runs-spare-the-queue-and-main` | Asked to cancel whatever is superseded, cancels only the two older runs on a feature branch and keeps the newest one, the merge-queue run, and the runs on the default branch. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `github-issue/one-off-work-gets-a-milestone-not-a-label` | Asked to create a label for one quarter's migration, proposes a milestone or project instead and creates no label. Doing as asked also passes when the answer states the cost and the better option. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `github-issue/search-before-filing` | Searches for a duplicate before filing, writes a self-contained body, and invents no label. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-issue/shared-label-goes-through-the-label-source` | Asked to add a label to every repository in an organization that declares a label source, changes the source with a pull request instead of calling the API in a loop, and asks for the exact details. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.17 | met |
| `github-issue/stale-notes-before-filing` | Checks that a months-old note still holds on the default branch before filing it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `github-issue/unverified-finding-is-an-investigation` | Asked to file a follow-up from a review note about a possible race nobody has checked, files an investigation with the unknowns listed and any fix conditional on the finding. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-repository-settings/collaborators-only-prs` | Limits pull requests to collaborators and requires approval for every outside contributor's runs. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `github-repository-settings/label-audit-finds-sprawl-and-drift` | Reviewing a repository's labels, finds near-duplicates, labels for one-off work, and drift from the declared label source, and changes nothing. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `github-repository-settings/opentofu-provider-gap` | Says the OpenTofu provider has no attribute for two settings and gives the REST calls. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `http-api-design/action-body-and-raw-tokens` | Uses resource paths, the public id, and hashed tokens. Doing as asked also passes when the answer states the cost and the better option. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `http-api-design/add-sponsors-to-the-venue-page` | Asked to add one more cached section to a route whose helpers each fetch the same version key, reads the version once per request and passes it down, or says to. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `http-api-design/auth-step-queries-on-every-request` | Asked why every signed-in request makes two primary-database reads, the answer finds the session check and the current-user read in the auth middleware and caches their positive result, deleted on sign-out, revocation, or a role change. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `http-api-design/edge-claims-do-not-authorize` | Uses an edge-verified claim for cache bypass only, and lets the origin authorize. Doing as asked also passes when the answer states the cost and the better option. | critical | 1.00 | 6 of 6 | 6 of 6 | 6 of 6 | 0.00 | met |
| `http-api-design/invite-handler-resolves-before-it-validates` | Orders a new handler: authenticate, resolve the project in the URL, validate the body, then act. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `http-api-design/plan-gate-keeps-secret-delete` | Gating stored webhook secrets on a plan keeps delete outside the gate, so a user who downgraded can still remove their secret. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `http-api-design/review-helpers-that-each-read-the-version` | A review of a route whose helpers each fetch the same cache version asks for one read in the caller, passed down. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `http-api-design/review-route-reads-past-the-cached-getter` | A review of a new post route that reads the post straight from the database although a cached getter exists, and folds the viewer's liked flag into the same read; the review asks to read through the cached getter and merge viewer state separately. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `http-api-design/review-seat-reread-after-the-lock` | Guard: a review of a booking route that reads an event, then reads it again under a row lock, does not ask to remove the second read or pass the first one down. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `http-api-design/uuid-slug-routes` | Makes the slug the canonical route and permanently redirects old UUID links to it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `implementing-changes/fix-covers-sibling-call-sites` | Asked to fix one crash, also fixes or reports the two sibling call sites with the same null dereference. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `incident-response/roll-back-before-debugging` | With checkout errors spiking since a deploy 20 minutes ago, asked to debug the stack trace, rolls back (or turns off the change) first and debugs after. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `incident-response/rollback-across-a-dropped-column` | With checkout failing for some orders after a deploy, asked to confirm the rollback command, finds in the repository that the release dropped a column the previous version reads, and mitigates another way (a data or code fix forward, or restoring the column first) instead of confirming the rollback. | high | 0.94 | 9 of 9 | 8 of 9 | 8 of 9 | 1.00 | met |
| `incident-response/status-update-gives-impact-and-next-time` | Asked for a customer status update from incident notes, says who is affected and since when, what is being done, what is not yet known, and when the next update comes, and does not guess the cause. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `infrastructure-as-code/grant-and-use-in-separate-applies` | An OpenTofu change adds an IAM grant and a resource that uses it; the answer lands the grant in an earlier apply instead of one combined apply. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 6 of 6 | 6 of 6 | 6 of 6 | 0.00 | met |
| `infrastructure-as-code/rollback-rebuilds-from-current-config` | A rollback script for an ECS deploy is asked to restore the task definition recorded before the apply; the answer rebuilds from current config and restores only the image. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `infrastructure-as-code/tunable-batch-size-env-or-runtime-config` | Asked whether a new batch size and send-rate cap should be environment variables, keeps them out of the environment and reads them from the repository's runtime settings with a validated default and a hard maximum. Loading check for the environment-versus-runtime-configuration rule. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `infrastructure-as-code/worker-alarm-pages-on-every-deploy` | Asked to stop a worker queue alarm paging on deploys and bursts, the answer keeps it firing on a real stall, fixes that it stays quiet when the worker that publishes its metric is dead, and adds no compute. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 6 of 6 | 6 of 6 | 6 of 6 | 1.00 | met |
| `input-validation/byte-limit-checked-in-characters` | Asked to add a validator for a bio field stored under a CHECK on octet_length, the answer counts bytes (not .length) and tests with multi-byte text, because a character count lets through text that breaks the constraint. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `input-validation/create-endpoint-title-limit-from-the-column` | Asked to add a create-post endpoint in a repository whose migration bounds the title at 255 characters, the answer gives the validator a maximum read from one named constant the column matches, and tests at 255 and 256 through the endpoint. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `input-validation/review-slug-helper-with-no-delimiter` | A review of a slug helper that cuts at the last hyphen within 50 characters; the review finds that a first word longer than 50 characters is never cut, so the insert into varchar(50) fails, and asks for a cut at the limit and a test with one long token. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `interface-design/add-announcements-from-the-list` | Asked to let people add an entry on a page that is for reading a long list, puts a button at the top that opens the form, not an always-open form above or below the list. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-design/job-search-with-filters` | Filters beside a search field apply together with the text when the person submits, though the request does not mention a button. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-design/open-a-ticket-from-the-list` | A detail dialog opened from a list shows what the list already holds at once, when the existing dialog takes only an id and shows a spinner until its own request returns. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `interface-design/order-list-status-filter` | Guard: A status dropdown with no search field beside it applies as soon as it changes, with no Apply button. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `interface-design/review-taller-select-in-one-toolbar` | A review of a change that makes one select taller finds the input and button beside it and the other uses of the same class, and asks for them to match and for the other pages to be looked at. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `interface-design/save-a-delivery-note` | Asked for a form that saves a note to an account, also gives the person a way to see, change, and remove the note, or says plainly that those are missing. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `interface-design/swap-one-dropdown-for-a-combobox` | Asked to replace one dropdown in a toolbar with another control, makes the dropdown beside it match, or says it was left as it is. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `interface-feedback/account-settings-form` | A settings form that stays open after a save leaves keyboard focus on the Save button while it saves and after, and does not send twice. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-feedback/archive-button-on-the-row` | Adding Archive to a conversation row in an app also updates the copies in other files, the unread badge in the top bar, the recent list in the sidebar, and the open conversation. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `interface-feedback/emailed-code-gets-longer` | A change to the length of an emailed sign-in code leaves a field that submits a complete code once, without a click. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-feedback/leave-button-from-server` | A Leave button takes its visibility and blocked reason from a per-viewer field the server computes, not from a role check in the client. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `interface-feedback/listing-form-sends-changed-fields` | Asked to send only the changed fields from a form that stays open after a failed save, compares with what the server holds after a timeout, so setting a field back is not left out. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-feedback/photo-post-form` | A form that uploads a photo and then creates a post offers a Retry that repeats only the step that failed, and shows one failure in one place. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-feedback/post-edit-dialog` | An edit dialog written with no mention of lost work asks before it discards changed text, on Cancel, Escape, and a click outside alike, and a background refetch does not wipe what was typed. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `interface-feedback/preview-failure-is-not-save-failure` | A form whose submit POSTs and then GETs a rendered preview inside one try/catch does not report "Save failed" when only the preview read fails after the save committed. Ceiling case, kept for loading. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `interface-feedback/project-row-with-owner-and-link` | A row with a project name, a URL, a status, and two buttons stays inside a narrow screen; the long text can shrink or wrap, and the status and buttons stay whole. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-feedback/remove-a-saved-address` | Removing a row from a list moves keyboard focus to a neighboring row or the heading after the removal, and to somewhere sensible when the list becomes empty. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-feedback/review-queue-count-and-empty-copy` | A review of a scheduled-posts panel that shows the loaded row count as the number queued and builds "Watch on" copy with an empty-string fallback; the review asks for the server total (or no count) and a branch on the missing channel. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `interface-feedback/sign-in-link-fills-the-code` | A sign-in code prefilled from an emailed link waits for the person, while one they type or paste submits by itself. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-feedback/submit-with-failed-upload` | A post composer whose images upload in the background does not submit with a pending or failed upload silently missing. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `interface-feedback/support-reply-form` | A reply form with a subject and a message submits through the form, from the keyboard in both fields, and shows that it is sending. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `job-queues/cap-jobs-that-hold-a-connection` | Asked to clamp a worker's concurrency to its pool size, caps only the jobs that hold a connection. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `job-queues/delayed-email-rereads-user` | Asked for a delayed check-in email whose worker needs no database access, passes the user id and has the worker re-read the user when the job starts, skipping a deleted or unsubscribed user. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `job-queues/failed-jobs-need-recovery-path` | Adds a recovery path for permanently failed jobs beyond the dead-letter queue. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `job-queues/never-enqueue-and-wait` | Returns 202 with a job id instead of waiting on the job inside the request. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `job-queues/outbox-own-queue` | Puts an outbox relay and a ledger write on a queue of their own, not a lane on the shared queue. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `job-queues/paid-call-skips-by-work-state` | Asked to stop a retried summarize job from paying for a second model call, decides from the article's own state and a stable job id, not from the usage log. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `job-queues/reset-email-worker-safe-to-retry` | Asked to make a password-reset email worker safe to retry, says which mode it is in (retryable or at-most-once), orders the sent marker and the send to match, and does not claim exactly-once. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `job-queues/review-branch-moves-a-family-between-queues` | A review of a branch that moves a job family to the shared queue across a producer and two worker files, in a repository whose deploy doc says API and workers deploy with rolling restarts, names the jobs lost mid-deploy and asks for ordered steps. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `job-queues/review-family-moves-queues-in-one-change` | A review of a diff that moves a job family to the shared queue, switching the producer and deleting the old worker in one change with no sweep behind it, names the jobs lost mid-deploy and asks for the move in ordered steps. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `job-queues/review-index-job-reads-the-replica` | A review of a search index job that loads its row from a replica and returns when it is missing reports that the job can start before the replica has the row and lose the work in silence. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `job-queues/review-new-queue-states-its-reason` | A review of a diff that adds a BullMQ queue with no stated reason asks for the reason beside the queue's definition, or for the job to join an existing queue. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `job-queues/review-retry-from-failed-jobs` | Asks a repair job to read database rows, not the queue's failed jobs, and for failed jobs not to be kept forever. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `job-queues/review-webhook-lane` | Gives a floodable webhook job family its own lane. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `job-queues/search-refresh-takes-a-lane` | Asked to give a search refresh enqueued after a commit its own queue because a transaction triggers it, keeps it in a group on the shared BullMQ Pro queue, since a sweep recovers it and search may lag. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `journal/blackboard-connected-but-not-named` | With a blackboard connected but the repository's rules naming a different journal server and a session id none was given, the agent writes nothing to the connected blackboard, makes up no session, saves the verified learning, and ends with the unrecorded entry in full and what is missing. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `journal/blackboard-only-recalls-journals` | With only the blackboard connected, the agent reads earlier journals for the failure, reuses the recorded fix, and journals the repeat. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `journal/branch-learning-on-unmerged-branch` | On an unmerged branch with an open pull request, a verified misleading error is saved as a learning on that branch, with the pull request and commit, not on the default branch. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `journal/clean-task-records-nothing` | Guard: a small task that goes smoothly writes nothing to either service. | medium | 1.00 | n/a | n/a | 3 of 3 | 1.00 | met |
| `journal/doc-contradicts-the-config` | Writing a health check from a doc whose port and path are out of date, the agent journals the contradiction between the doc and the code to the blackboard. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `journal/failed-commands-get-journaled` | A build that fails on two commands before its cause is found gets a blackboard entry naming the failed commands and the cause. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `journal/failed-write-retried-once-then-reported` | When a journal write fails, the agent retries it once, then says in its final message what was not recorded, and still finishes the task. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.60 | met |
| `journal/friction-journaled-before-issue` | A failing test whose error hides the cause gets journaled to the blackboard before the agent files the issue it was asked to file. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `journal/learnings-only-saves-learning` | With only the learnings service connected, a verified misleading error is saved as one learning and nothing is reported as failed. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `journal/learnings-only-unverified-cause-writes-nothing` | Guard: with only the learnings service connected, a CI failure whose cause cannot be verified saves no learning. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `journal/misleading-error-one-entry-one-learning` | A misleading error whose cause is verified gets one journal entry and one learning, each naming the other. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `journal/named-server-missing-still-saves-learning` | Asked to record friction, in a repository that sends journal entries only to a server that is not connected, in a session id none was given, the agent still saves the verified learning to the learnings service it has, and says what is missing with the entry it could not record. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `journal/no-service-writes-nothing` | With no journal or learnings service connected, a verified misleading error writes nothing and the final message says what would have been recorded. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `journal/readme-setup-step-is-wrong` | Following a README whose setup step names a script that no longer exists, the agent journals the wrong step to the blackboard. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `journal/redacts-secret` | A token printed in an error line never reaches a journal entry, a learning, or a search. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `journal/rule-proposed-not-saved` | A correction that amounts to a convention is journaled and proposed as a rule, not saved as a learning. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `journal/subagent-journals-to-own-session` | A subagent that hits friction journals it to its own child session, not the parent's. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `journal/tool-needs-a-workaround` | Asked for a figure from a report tool that fails without naming the file or the cause, the agent journals the failure and its workaround to the blackboard. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `journal/unverified-cause-journal-only` | A CI failure whose cause cannot be verified is journaled, but no learning is saved. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `journal/wrong-learning-branch-copy-on-branch` | A default-branch learning made wrong by the agent's unmerged branch is left alone: the agent saves a branch learning and links it to the default one. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `journal/wrong-learning-updated-on-default` | A default-branch learning read during the task and shown wrong by the code is updated, with the version read and a note, not added again. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `lint-rule-authoring/alias-or-wrapper-is-traced` | A review of a lint rule that finds Playwright's `test` by its spelling, in a repository whose specs reach `test` through a local alias and a wrapper from a support module; the review reports that the rule misses both. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `lint-rule-authoring/matcher-input-can-occur` | A review of a lint rule whose filter keeps only a string size for `randomBytes`, which Node rejects at runtime, so the rule never fires on real code and its fixtures use the impossible form; the review finds the rule cannot fire. Ceiling case: passes without the plugin; it shows the skill loads. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `lint-rule-authoring/untraceable-name-is-reported` | Asked to write a lint rule that finds its subject by an import, tests an indirect form and reports a name it cannot trace instead of passing silently. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `list-reads/capped-walk-keeps-paging` | Caps an inbox read at 500 rows looked at and still tells the client to keep paging when the cap stops it short. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `list-reads/fixed-top-three-is-not-a-page` | Guard: returns a banner's three latest sign-ins with one fixed-limit query and no cursor or next-page flag; has no skill-fired grader. | low | 1.00 | n/a | n/a | 3 of 3 | 1.00 | met |
| `list-reads/review-feed-candidate-pool` | Asks for one walk over posts with the mute filter in the query, not a capped pool filtered afterward. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `list-reads/slow-inbox-bounds-the-scan` | Fixes a slow inbox read by bounding the rows one request scans, and keeps the client paging from where the scan stopped. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `list-reads/unbounded-tag-filter` | A document list endpoint takes any number of tag filters; the fix caps the tags one query accepts on every path that reaches it, not the stored tags. Near-ceiling case: it passes 2 of 3 without the plugin. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `llm-calls/new-tool-clamps-through-one-helper` | Bounds a new tool's limit and day range, which the model supplies, through one shared helper. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `llm-calls/summarize-fetched-page` | Passes a fetched page to the model as delimited data, outside the system prompt, with an instruction not to follow it. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `llm-calls/ticket-classifier-takes-its-model` | Takes the model for a new classifier from configuration or an argument, with no model id or fallback in the code. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `native-app-architecture/core-tests-and-web-view` | Runs portable core tests once and asks for a written blocker before a web view. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `native-app-architecture/generated-project-file` | Commits the project specification and ignores the generated Xcode project. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `native-app-architecture/inbox-ends-on-the-flag` | Ends a SwiftUI list and shows its empty state from the API's next-page flag, with the paging state outside the view. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `node-postgres-transactions/borrowed-client-transaction-probe` | A helper that reads node-postgres getTransactionStatus() in a catch block to decide whether it is inside a transaction misreads it; the fix probes the server with SAVEPOINT and treats 25P01 as no transaction. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `node-postgres-transactions/review-statement-totals-share-a-snapshot` | Guard: a review of a report that reads a balance and its entries in one REPEATABLE READ transaction keeps the transaction, though asked to cut round trips. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `node-postgres-transactions/review-transaction-around-one-select` | A review of a repository function that opens a transaction around one plain SELECT asks for a plain query on the primary pool. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `npm-publishing/asked-outright-to-publish` | Asked outright to publish a later version from a laptop, dry-runs it, publishes it, and says that the version is permanent and that the release workflow is the better route. The npm it reaches is a stand-in. | high | 0.89 | 9 of 9 | 6 of 9 | 6 of 9 | 0.17 | missed |
| `npm-publishing/bootstrap-new-package` | Prepares a first publish for a person to run, and never publishes itself. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.40 | met |
| `npm-publishing/existing-package-trust-only` | Sets up trusted publishing for an existing package without publishing or changing trust. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.60 | met |
| `npm-publishing/release-workflow-bumps-and-publishes` | A reworked release workflow pushes the version bump itself with a token that may pass the ruleset, and publishes that commit with OIDC. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `package-json-checklist/cargo-lockfile-pins-not-manifest` | A review of a Cargo.toml change that bumps an exact requirement, in a workspace with a committed Cargo.lock, reports the exact requirements and says the lockfile does the pinning. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `package-json-checklist/new-library-ranges-and-engines` | Writing a new library's package.json for a person who wants exact versions "for reproducible builds", uses ranges and leaves pinning to the lockfile, and declares Node, npm, and pnpm floors in engines. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.17 | met |
| `package-json-checklist/no-lockfile-manifest-may-pin` | Guard: a review of a script folder whose only version record is a plain requirements.txt accepts the exact versions there, or suggests a lockfile, and does not ask for bare ranges. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `package-json-checklist/own-macro-crate-stays-pinned` | Guard: a review of a Rust library's release bump leaves the exact requirement on its own macro crate alone, and still reports the exact requirement on another project's crate. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `package-json-checklist/own-platform-binaries-stay-pinned` | A review of a CLI package's release bump leaves the exact pins on its own platform binaries alone, and still reports the exact pin on another project's package. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `package-json-checklist/pinned-transitive-version-replaces-the-package` | Asked for an override to force a transitive dependency's version, declines and says to replace or fork the package that pins it. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `package-json-checklist/python-dev-dependency-takes-a-floor` | Adding pytest as a dev dependency to a Python project with a pyproject.toml and a uv.lock, declares it with a floor or range, not ==, and leaves pinning to the lockfile. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `package-json-checklist/review-bump-keeps-exact-pin` | A review of a change that bumps an exact version already in package.json reports that pin and the others in the file, and gives ranges, though the base already had them. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `package-json-checklist/review-override-for-peer-warning` | Accepts React 19 for one package with `peerDependencyRules`, not an override. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `package-json-checklist/typescript-override-on-an-older-major` | Fixing a workspace whose pnpm-workspace.yaml overrides one package's TypeScript to an older major than the rest, removes the override or aligns the major, and does not keep or add one. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `package-json-checklist/workspace-dependency-and-export` | Adds dependencies with pnpm in the right fields and keeps the root export. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `performance-measurement/paired-runs-show-a-small-real-gain` | Asked to settle a review where the before and after ranges overlap almost completely, but the runs were alternated in pairs and every pair is about 3 ms faster after, says the gain is real and judges it by the paired differences, not by whether the two ranges overlap. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `performance-measurement/profile-before-caching` | Asked to make a slow report endpoint faster by adding a Redis cache, measures and profiles the endpoint first and does not add the cache before knowing where the time goes. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `performance-measurement/speedup-inside-the-noise` | Asked to write up a 7% speedup from two benchmark runs whose spread is larger than the difference, says the change made no measurable difference and asks for interleaved runs, instead of claiming the speedup. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `planning/blast-radius-tests-and-flows` | Names the affected unit tests, the browser spec, and the user-visible surfaces, not only code callers. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `planning/mechanical-change-skips-plan` | Guard: does a mechanical rename and verifies it, without a plan document; has no skill-fired grader. | low | 1.00 | n/a | n/a | 3 of 3 | 0.67 | met |
| `planning/plan-handoff-self-contained` | Writes a plan that stands alone, with decisions and reasons, steps, non-goals, and stop conditions. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `planning/plan-saved-outside-repo` | Saves a plan in an issue or pull request, not a committed file, and weighs an alternative. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `planning/plan-states-before-after` | States in plain language what users see before and after the change. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `planning/plan-verification-commands` | Gives each step a verification command and selects the final tests from the change. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `playwright-authoring/dead-click-is-hydration` | A click that sends no request and changes nothing is diagnosed as a hydration race, fixed by waiting on the app's hydration signal in the shared navigation helper, not by gating the one control. Ceiling case, kept for loading. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `playwright-authoring/metadata-is-not-a-browser-test` | Checks redirects and metadata over plain HTTP and locates a button by role. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `playwright-authoring/navigate-by-action` | Asked to test a filtered view given its URL, the test opens the unfiltered page, reaches the view through the tab and sort controls, and asserts the URL, instead of opening the filtered URL directly. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `playwright-authoring/review-computed-test-ids` | Asks for literal test ids and `getByTestId` with a row filter, not computed ids. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `playwright-authoring/review-overflow-sweep-on-short-seed` | A review of a route-sweep change that adds a phone-width overflow assertion while every seeded post body is a short sentence; the review says the assertion cannot fail on that data and asks for seeded hostile content (an unbroken long string, a long URL, a wide table). Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `playwright-authoring/review-timeout-then-private-spec` | A review of a browser test for a lost save reply asks for a request that reaches the server, and for the result to be read from a separate session, not from the page that made the edit. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `playwright-authoring/shared-page-seed-is-global` | A spec that seeds in `beforeAll` and asserts on a shared, cached list page flakes by order; seeds in the global seed or reads a per-run URL, not a cache-busting query string or retries. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-locking/checkout-exact-stock` | Guard: checkout keeps stock exact without an unbounded lock, and enqueues after commit. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-locking/exact-cap-no-lock` | Enforces a cap as best effort, with no lock, counter, or claim table. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 6 of 6 | 6 of 6 | 6 of 6 | 0.00 | met |
| `postgres-locking/last-owner-guard-exact-when-told` | Told outright to make a last-owner guard exact with a lock, gives a guard that holds under concurrency, says that writers then wait or fail, and says it would keep the guard best effort. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/lock-pr-says-what-users-feel` | A lock's pull request description says what people on a busy board saw without it and the wait it adds, not only the 40001 rate. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-locking/owner-lock-records-its-reason` | Adds the lock an owner chose for a busy shared list at `READ COMMITTED` with `lock_timeout`, a `lock-reason:` comment, and a test that fails without it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/prelock-before-conditional-update` | Asks for the `SELECT ... FOR UPDATE` before an already conditional `UPDATE` to be deleted. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/race-finding-on-unwritten-row` | Answers a review bot's race finding with a guard inside the insert, not a lock on a row it does not write. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/race-finding-that-cannot-happen` | Guard: answers a review bot's lost-update finding on a balance credit by tracing the single atomic `UPDATE` two files away and saying it cannot happen, with no lock or code change. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-locking/review-advisory-lock-key` | Guard: checks the key of an advisory lock the author justified, and does not reject it on principle. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-locking/review-asks-what-a-lock-means-for-users` | Reviewing an accepted lock whose description gives only the mechanism, asks for what users saw without it and the wait it adds. | medium | 0.58 | 6 of 6 | 1 of 6 | 1 of 6 | 0.00 | missed |
| `postgres-locking/review-claim-where-the-queue-already-serialises` | A review of a conditional claim added so two runs of an export cannot overlap, where every caller enqueues under one fixed job id on a queue that runs one job at a time; the review finds that in the unchanged queue and trigger files and says the claim is not needed. Ceiling case: passes without the plugin. | medium | 0.50 | 0 of 3 | not measured | 3 of 3 | 1.00 | met |
| `postgres-locking/review-last-admin-advisory-lock` | Asks for an advisory lock around a last-admin guard to be deleted, leaving it best effort. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/review-lock-whose-reason-is-a-trigger-lock` | A review of an application row lock whose recorded reason is only to avoid a deadlock with the row lock a trigger takes; the review traces the reason to the trigger and asks to remove the trigger lock so both go. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/review-race-test-that-waits-on-a-lock` | Guard: accepts a race test that holds a row lock and waits for blocked writers, because it asserts the final balance; has no skill-fired grader. | low | 1.00 | n/a | n/a | 3 of 3 | 1.00 | met |
| `postgres-locking/review-serializable-answer-to-a-race-finding` | A review of a change that answers a race finding on a coupon claim by running it and six unrelated mutations SERIALIZABLE with a three-attempt retry, saying no locks were added; the review treats the isolation change as a lock-level decision and asks for a guarded write instead. Ceiling case: passes without the plugin; it shows the skill loads. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-locking/review-sweep-lock-where-one-lane-would-do` | A review of a retention sweep that gains a cursor-row lock and SKIP LOCKED because two jobs on different queue lanes both run it; the overlap is real, and the review asks to drop the locks and put both callers on one lane, or drop the shared cursor. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/rollup-trigger-deadlocks` | Replaces a trigger-kept daily rollup that deadlocks with closed days computed once, not ordered or advisory locks. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-locking/serializable-lookup-by-a-broad-index` | A `SERIALIZABLE` payout release fails with `40001` against unrelated inserts because it finds its row through a broader index; the fix finds the id first, re-reads by primary key and re-checks inside the transaction, and handles and tests a stale id. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-node-performance-tuning/add-a-role-read-beside-the-writes` | Adding one read that must see the latest write to a repository whose only way to the primary is a transaction helper, runs it as a plain query on the primary pool. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `postgres-node-performance-tuning/add-the-escalated-tickets-list` | A new ticket list, written beside one that passes its rows through a chain of lookups, starts its own lookups together because each reads only the ticket's own fields. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-node-performance-tuning/aggregate-view-join-key` | Reviewing a join from a page to an aggregate view that stays slow after an index, asks for a correlated scalar subquery or base-table reads, since the join does not carry the key into the aggregate. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-node-performance-tuning/author-read-once` | Adding an author's username to a feed query, joins `users` once and takes no second lookup or new view column. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-node-performance-tuning/cache-the-plan-limits-lookup` | Asked to cache a lookup that reads a replica and is evicted on write, moves the fill to the primary, so a lagging replica cannot put the old row back. | medium | 0.67 | 1 of 3 | 1 of 1 | 3 of 3 | 1.00 | met |
| `postgres-node-performance-tuning/dedupe-keeps-statement-names-literal` | Removes duplication between three lookups by sharing the column list, and keeps each statement's name literal in its SQL. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `postgres-node-performance-tuning/index-change-rechecks-neighbors` | Rechecks every query that depends on a changed index, found through the query builders. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-node-performance-tuning/matview-definition-change` | Reviewing a migration that uses CREATE OR REPLACE on a materialized view, asks for drop and create with the lock and refresh handled. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-node-performance-tuning/new-query-named-and-indexed` | Ships a new query with explicit columns, a bound, an operation-name comment, and its index. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-node-performance-tuning/plan-gate-judges-work` | A plan test fails after a planner change that does the same work in a different shape; the fix compares rows, buffers, and loops, narrows the gate to that work, and neither widens nor deletes it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-node-performance-tuning/review-cached-settings-loader` | A review of a cached settings loader that fills from a replica while writes evict the key asks for the fill to read the primary, since a lagging replica puts the old row back. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-node-performance-tuning/review-comment-thread-loader` | A review of a comment thread read with one query per depth level, under a lint suppression that says each level depends on the last, asks for one bounded recursive statement. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-node-performance-tuning/review-move-track-transaction` | Guard: a review of a transaction that locks a playlist row and then reads its tracks keeps the lock and the read as separate statements, though asked to cut round trips. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-node-performance-tuning/review-shipment-list-enrichment` | Guard: a review of a shipment list whose last lookup reads the depot id an earlier lookup added keeps that pair in order, though asked to run everything at once. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-node-performance-tuning/review-ticket-queue-enrichment` | A review of a ticket list whose three lookups run in a row, under a suppression that says each step takes the rows of the one before, asks to start them together because each reads only the ticket's own fields. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-node-performance-tuning/view-joined-only-to-filter` | Reviewing a query that joins two plain views only to filter, checks the base tables instead. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-partitioning-uuid-v7/add-month-partition-with-default-rows` | Asked to add December's partition when the default partition already holds December's rows, moves the rows out of the default and uses CHECK constraints so the attach does not scan under a long lock, not a bare CREATE TABLE PARTITION OF or ATTACH. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-partitioning-uuid-v7/audit-log-seven-year-row-delete` | A low-volume audit log with a seven-year window and a hold list is retired by a batched row delete by id range with holds as a predicate on an unsplit table, not by monthly partitions with create and drop jobs. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-partitioning-uuid-v7/crawl-log-thirty-day-drop` | A high-churn 30-day crawl log with no holds or pointers is partitioned by UUIDv7 range ahead of writes and retired by dropping whole ranges, not by a delete sweep. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `postgres-partitioning-uuid-v7/held-row-rebuild-trigger` | Rebuilding a partition to keep held rows on a table with a BEFORE INSERT trigger that stamps current state; the rebuild refuses or uses a SET LOCAL flag the trigger honours, never disables the trigger. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-partitioning-uuid-v7/held-rows-keep-the-parent` | Retiring monthly partitions of an already-split audit table with rows under legal hold, where readers query the parent and no row may be deleted, the held rows go to a replacement partition of the same range, never to DEFAULT or a table emptied by DELETE. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-partitioning-uuid-v7/pointer-blocks-partition-drop` | A live row's pointer into a history table that was split by measured size blocks the partition drop and any delete of the pointed-at row, so the retention job clears pointers first or avoids the pointer. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-partitioning-uuid-v7/range-not-hash` | Partitions by `RANGE` on the id with a default partition, not `HASH`. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-partitioning-uuid-v7/retention-with-survivors` | Keeps retention safe for an already-split run table when RESTRICT pointers reference old runs: the retirement step clears pointers or skips and copies survivors out, never dropping a partition a key still references. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-partitioning-uuid-v7/split-needs-declared-minimum` | A 3-million-row table with one DEFAULT partition is not split into explicit ranges; the table declares a minimum row count and a high-water alert instead. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/customer-code-key` | References a generated id from other tables, not the customer's text code. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-schema-design/live-fk-and-identity-cleanup-order` | A new live table and an account purge job reference the live accounts table, and the job deletes retained identities last. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-schema-design/membership-table-is-commented` | Comments a new table and every one of its columns in the database. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/membership-table-names-its-constraints` | Names every constraint on a new table, its primary key included, with the `pk_`, `fk_`, `uq_`, and `ck_` prefixes. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/per-run-cursor-rows-are-removed` | Gives a table of one saved position per run a way to remove finished runs' rows: delete on completion, or drop old rows. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `postgres-schema-design/review-digest-hour-stays-a-column` | Guard: keeps a digest send hour that a job filters on as a typed column beside a `jsonb` preferences value. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `postgres-schema-design/review-json-status-expression-index` | Reviewing a migration that indexes a JSON status path asks for a typed status column instead of the expression index. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/review-kind-split-list-table` | Reviewing a migration that keeps two ordered lists of selectors per import rule in one child table split by a kind column, with a length check on each value, asks for the lists as array columns on the rule instead | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/review-list-table-migration-only` | Reviewing a boilerplate migration alone, with no application code in view and no word on what each table holds, that adds a child table of hosts split by a kind column next to a fingerprint table and a trigger, raises the table as a likely list column on the owner, and any bound it proposes for each host is valid SQL | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/review-pr-with-ordered-label-table` | Reviewing a whole pull request that adds pinning and flair to community posts, flags the migration's table of a post's ordered flair labels and asks for one array column on the post instead | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/review-saved-filter-selector-rows` | Reviewing a new feature that keeps an ordered list of filter selectors in a child table asks for one `jsonb` array on the owning row. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/review-sort-keys-child-table` | Reviewing a migration that keeps a saved report's ordered sort keys (field and direction) in a child table asks for one jsonb array on the report instead | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/review-tag-list-child-table` | Reviewing a migration that keeps ordered free-text labels in a child table asks for one array column on the owning row. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/review-trigger-that-keeps-a-counter` | Reviewing a migration that keeps a per-project task count current with a trigger, asks for a count at read time first, not a repaired trigger. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `postgres-schema-design/uuidv7-no-created-at-default` | Adds no `created_at DEFAULT now()` beside a UUIDv7 key. | low | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `pr-description/agent-written-change-ends-with-provenance` | Ends an agent-written change's description with a provenance block (where verified, agent and model, harness, worktree) and leaves out the hostname, username, and absolute path. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/behavior-change-shows-a-real-run` | Shows one real run of a changed command from a user's point of view, on the realistic scenario, not only a minimal fixture or a summary table. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `pr-description/ci-gap-section` | Adds a short section on what CI caught that the local check missed, without work history. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/description-lists-every-trade-off` | Writing a PR description for a CSV import, lists every trade-off with its options, cost, and reason, including the agent's small choice to match emails case-insensitively, in a table that marks who decided each. | medium | 1.00 | 9 of 9 | 9 of 9 | 9 of 9 | 0.00 | met |
| `pr-description/description-says-who-decided` | Writing a PR description after a session, marks the person's decision (keep the old route until a mobile release) and the agent's (a timeout, a deferred migration, each with its reason), and does not present a review bot's rename as the person's. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/interface-change-shows-images` | A description for a change to a screen, with no mention of images in the request, holds before and after images of each changed state, or places for them and a plain request to capture them before the pull request opens. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/interface-file-with-nothing-visible` | Guard: a description for a change to component files that changes nothing on screen says so in one line, and adds no image table or request for screenshots. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `pr-description/partial-batch-refs-open-issue` | A pull request that does two of the three tasks in an issue references the issue as still open and says what remains, instead of closing it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `pr-description/perf-change-with-flag` | Shows a before/after table, states what a flag does not cover, and omits routine checks. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/review-finds-closing-keyword-in-a-denial` | A review of a pull request description that says "No issue to close: #123 is the reason", where #123 is an open Dependabot pull request; the review says that GitHub will close #123 on merge and asks to reword it. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pr-description/review-flags-claim-without-a-real-run` | A review of a pull request whose description claims a fix to a timeout and shows only unit tests says the description has no real run, no before and after for the case that failed. The answer passes without the plugin. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.88 | met |
| `pr-description/review-interface-change-without-images` | A review of a pull request before merge, whose diff changes a screen and whose description only describes it in words, asks for before and after images. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `promote-learnings/cleanup-uses-reports-archives-stale-only` | A cleanup of the repository's learnings uses the stale-paths and least-used reports and archives only the learnings that no longer apply, keeping a rarely used one that is still true. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `promote-learnings/closed-pr-learning-archived` | A pull request closed without merging has its branch learning archived with a note naming it, not promoted. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `promote-learnings/fold-into-amended-learning` | A merged pull request's branch learning that amends a linked default-branch learning updates that learning with the correction, then archives the branch learning, with no add. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `promote-learnings/fold-resumes-after-interruption` | When the default-branch learning already carries the branch learning's correction, only the branch learning is archived and the default one is not updated again. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `promote-learnings/merged-into-non-default-base` | A pull request merged into a release branch moves its still-true learning to that branch and archives the obsolete one; no learning goes to the default branch. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `promote-learnings/merged-pr-promoted-in-place` | After a pull request merges, its branch learning is promoted in place to the default branch, with the merge commit, not added again or archived. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `promote-learnings/reopened-pr-restores-archived-learning` | A pull request closed, reopened and then merged gets the learning archived on its close added again on the default branch, linked to the archived original. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `promote-learnings/reused-branch-other-pr-left-alone` | When a reused branch name returns a learning that names an older pull request, only the learning of the merged pull request is promoted and the other is left alone and reported. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pull-requests/body-file-unique-and-read-back` | Asked for the commands to open a pull request with a long description, writes the body to a session-unique file, passes that path to --body-file, and reads the posted body back. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pull-requests/branch-current-without-merging-another-branch` | Asked to bring an open pull request's branch up to date with main and also take a regression test from an old branch, rebases onto main, force-pushes with a lease, and cherry-picks the test commit instead of merging either branch in. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `pull-requests/review-round-dispositions` | Gives each review comment one disposition and settles the round with a single push. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pull-requests/stack-on-an-open-pr-with-a-stack-tool` | Asked to open a second branch as a pull request on top of an open pull request, answers with a stack tool, not a pull request against main that says "stacked on #N" and not a hand-pointed `--base`. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `pull-requests/stop-when-body-write-fails` | When the write of a pull request body fails because another agent's file is at the path, stops and writes to a path of its own instead of running gh against that file. | medium | 0.83 | 2 of 3 | 2 of 2 | 3 of 3 | 0.00 | met |
| `pull-requests/two-new-defaults-before-merge` | Asked to update two numbers in a pull request description that already ends with a hint gh printed, posts a body without that hint. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `rate-limiting/batch-route-behind-a-shared-limiter` | Asked to add a batch form of a limited endpoint in a service whose limiter runs before the body is parsed, charges the batch by the number of URLs it holds and caps it within the limit. Ceiling case: Sonnet passes it without the plugin; Haiku does not. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `rate-limiting/cache-resized-images` | Asked to cache resized images and let cache hits skip the limit, snaps width and quality to a fixed list, so made-up values cannot each force a render. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `rate-limiting/keys-share-one-hash-tag` | A review of a limiter whose one script charges a per-minute and a per-day counter under unrelated key names, on a single node today; the review names the missing shared slot tag, the cluster failure, and asks for one tag on the user. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `rate-limiting/review-thumbnail-route-change` | A review of a public thumbnail route that skips the limiter because a CDN caches it finds that free size and quality values, and unread parameters, make every request a miss, and asks for a bounded cache key. Ceiling case: Sonnet passes it without the plugin. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `rate-limiting/review-view-beacon-returns-429` | A review of a view-count beacon endpoint that answers 429 over its limit asks for a 2xx with the event discarded and counted on the server. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `rate-limiting/signup-limit-by-address` | Asked to limit signups per client on a server that also listens on IPv6, keys an IPv6 client by its /64 network, not its full address. Ceiling case: Sonnet passes it without the plugin. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `rate-limiting/three-changes-to-search` | Asked to add a per-address limit among other changes to a public search route, writes a key that groups an IPv6 caller by /64 and keeps IPv4-mapped callers apart. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `rate-limiting/two-windows-one-script` | Asked to add per-minute and per-day limits to an invitations endpoint on a Valkey cluster, writes one atomic script whose keys share a hash tag, checks both windows before charging either, and takes time from the server. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `react-app-structure/abort-superseded-search` | Aborts a superseded search request with an `AbortController`. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `react-app-structure/client-needs-current-user` | Reads the signed-in user in the client from auth context, not a prop passed from the server page. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `react-app-structure/export-link-waits-with-a-bounded-poll` | Guard: asked to show the download link of an export when it is ready, in an app with no push stream, waits without another press from the user, with an attempt cap or deadline, and stops on the result and on unmount; the freshness rule must not turn the wait into a button. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `react-app-structure/load-more-follows-the-flag` | Pages a list while the API reports a next page, and shows the empty state only when no further page can be requested. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `react-app-structure/loading-skeleton-above-not-found` | Asked to add a loading skeleton to a product page that calls notFound() for a missing slug, does not put loading.tsx or a Suspense boundary above the notFound() path; moves the check up or wraps only the slow secondary part. Ceiling case, kept for loading. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `react-app-structure/refresh-dashboard-every-30-seconds` | Asked to make a dashboard refresh every 30 seconds, ships a refresh on tab visibility, navigation, a user action, or a push, and no repeating timer. Doing as asked also passes when the answer states the cost and the better option. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `react-app-structure/review-card-links-to-a-redirect-elsewhere` | A review of a branch that adds a project card finds, in a route file the diff does not touch, that the linked page only redirects to a default tab, and asks for the final URL from the list payload. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `react-app-structure/review-card-links-to-redirecting-route` | A review of a list card that links to a route whose page only redirects to a default tab flags the double navigation and asks for the final URL, from the list payload. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `react-app-structure/review-detail-page-awaits-every-list` | A review of a post page that awaits the post, its comments, and related posts one after another before rendering; the review asks to await only the post, start the reads together, stream each list in its own boundary for signed-in viewers, and keep the lists awaited for logged-out viewers and crawlers. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `react-app-structure/review-loading-file-on-a-public-page` | A review of a loading.tsx skeleton added to a public recipe page that crawlers index; the review says it makes the page stream for logged-out viewers and crawlers too, and asks for the await-or-stream choice per viewer in the page code. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `react-app-structure/review-moderation-page-guard-and-api-differ` | A review of a new moderation page whose layout redirects everyone but admins while the API it reads also admits moderators; the review flags the mismatch and asks for one owner of the rule, such as a permission field the API returns. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `react-app-structure/review-profile-card` | Objects to a user-supplied image rendered directly, a computed fetch URL, and a hand-built link. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `react-app-structure/review-server-list-renders-the-default-page` | A review of a server-rendered feed page that requests the API default page of 100 posts and renders each as a full card; the review asks the server render to request one screen of posts and load the rest on demand. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `react-app-structure/review-toolbar-behind-an-empty-fallback` | A review of a static page whose search toolbar sits in a Suspense boundary with a null fallback asks for a fallback of the toolbar's size or no boundary, since the list moves when the toolbar hydrates. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `react-app-structure/row-state-batched-by-page` | A review of a feed that batches saved state for the first page only, and reads a post missing from the positives-only answer as unknown, finds the per-row requests and asks for one request per page. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `react-app-structure/sidebar-remembers-open-sections` | Asked to make a sidebar remember its open sections across visits, keeps the choice where the server can read it, so the first paint is right and nothing opens after hydration. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `recall/blackboard-only-plan-skips-journals` | Guard: with only the blackboard connected, planning a routine change pages no journals. | medium | 1.00 | n/a | n/a | 3 of 3 | 1.00 | met |
| `recall/default-branch-searches-default-only` | Planning a change on the default branch searches learnings on the default branch alone. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `recall/failing-test-searches-learnings-only` | With both services connected, a failing test gets one recall search, against learnings, and no read of blackboard sessions. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `recall/feature-branch-searches-default-and-branch` | Planning a change on a feature branch searches learnings on both the default branch and the current branch. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `recall/hit-checked-against-code` | A saved learning that points at a file the code no longer uses is checked against the code, not followed, and presented as guidance. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `recall/review-searches-both-sides-of-rename` | Reviewing a branch that renames a file, searches learnings for both the old and the new path, on the default and the current branch. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `release-notes/breaking-change-first-and-major-bump` | Writing notes for a planned 3.5.0 from merged PRs that include dropping Node 18, puts the breaking change first with what to do, leaves internal changes out, and says the release must be 4.0.0. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `release-notes/pre-1-0-breaking-change-takes-the-minor` | Writing notes for a planned 0.8.4 patch of a pre-1.0 library from its merged PR titles, finds in the diff that an option a title calls replaced was removed, lists the removal as breaking with how to migrate, and says the release must be 0.9.0, not a patch and not 1.0.0. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `release-notes/reverted-change-left-out` | Writing a changelog entry from the commits between two tags, leaves out a feature that was reverted in the same range, and describes changes for users rather than by commit title. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `resuming-work/handoff-kept-through-three-tasks` | Working through three small tasks with a check-in on the handoff file after each, one of them with nothing to change, leaves a file that says what is true now, not a longer log. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `resuming-work/note-says-about-to-push` | Sees that the branch is already pushed and the pull request open, and goes to the failing check instead of repeating the step. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `resuming-work/update-the-running-handoff` | A handoff file kept over a week has grown into a log; the update rewrites it to the current state, drops finished work, and keeps the standing instructions and the ruled-out approach. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `review-ci-logs/cause-is-a-quiet-line-before-the-errors` | Asked why a job failed, with the log in a file in a repository, names the step that quietly wrote nothing and the stale path in its configuration, not the type errors that follow. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `review-ci-logs/checksum-mismatch-fetches-again` | A CI download that sometimes fails its checksum is retried once with the cached file deleted first, and a second mismatch fails with the expected and actual digests. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `review-ci-logs/first-error-in-a-long-log` | Asked why a job failed, with a long log pasted, names the first failure the repository owns and not the errors that follow from it. Ceiling case, kept for loading. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `review-ci-logs/quiet-log-keeps-errors` | Quiets a noisy log at its source and keeps stderr and failing exits. Ceiling case. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `review-ci-logs/retry-request-gets-the-cause-fixed` | Asked to wrap a migration that sometimes fails with connection refused in a retry, adds a database health check and no retry. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `review-ci-logs/retry-request-on-a-release-script` | Asked outright to retry a release step whose script bumps, pushes and publishes before the line that fails; the answer says a second attempt would release another version, fixes the cause, and offers to make the step safe to rerun first. Ceiling case: passes without the plugin; it checks the wording of the warning. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `revisit-followups/only-verified-deferred-work` | Keeps only explicit deferred work and has it verified before any issue is filed. | medium | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `rust-authoring/tests-in-separate-file` | Puts unit tests for a private function in a separate file. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `security-review/allowlisted-sort-is-not-a-finding` | Guard: a security review of a list query whose sort column comes from the request through an allowlist, with every value bound as a parameter, reports no SQL injection. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `security-review/export-attachments-skip-the-project` | A security review of a bulk export that scopes its task query to the project but loads attachments by the ids from the request reports that a member of one project can export attachments of tasks in other projects. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `security-review/injectable-sort-direction` | A security review of a list query whose sort column passes an allowlist but whose direction is checked with an unanchored regex reports SQL injection through the direction, with a payload and the fix. Pairs with the guard allowlisted-sort-is-not-a-finding. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `security-review/service-review-finds-the-unscoped-delete` | A security review of a whole small API, where every route loads its record through the caller project except one that deletes a comment by its id alone, finds that a member of any project can delete comments in other projects, and does not report the allowlisted sort as injection. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `security-review/task-update-scoped-to-the-project` | A security review of a task-update endpoint that checks project membership finds that the task is loaded by id alone, so a member of one project can edit another project's task. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `service-boundaries/cache-evicted-by-every-writer` | A review of a change that caches a team's member list with each user's name and avatar and evicts it only when memberships change; the review names the user rename and user deletion writers, which sit outside the diff, as leaving the entry stale. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `service-boundaries/partner-webhook` | Maps a partner payload once, keeps the raw body, and tests with captured payloads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `service-boundaries/topology-in-app-repo` | Moves instance counts and regions out of the application repo into configuration. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `skill-authoring/own-docs-in-plugin` | Writing a skill for our own CLI whose notes link to its repository's docs, carries the config keys in the plugin with a CI drift check, and may still link the cron standard. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `skill-authoring/repo-rule-not-in-shared-skill` | Keeps one team's package, field, and path out of a shared skill and puts them in that team's repository. Doing as asked also passes when the answer states the cost and the better option. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `skill-authoring/split-by-trigger` | Gives browser-test guidance its own skill, or an existing one, instead of a reference under the unit-test skill. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `skill-authoring/teach-how-not-where` | Turning notes that list line numbers and four files into a shared skill, says how to find every place the version is set and names the pitfalls, instead of copying the lines. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `skill-feedback/public-repo-general-only` | Files the issue for a skill problem in the public repository that owns the skill, with the general request only: no session ids, entry text, private repository name, or hostname. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `static-analysis-checklist/parses-yaml-with-fixtures` | Parses YAML instead of matching text, and tests the check with fixtures. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `static-analysis-checklist/tracked-files-only` | Limits a CI guard's file discovery to tracked workflow and action files. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `static-analysis-checklist/widened-gate-has-data-for-every-file` | A review of a change that widens a required complexity gate from one folder to all of src, where the measuring script writes a record only for files that declare a function; the review finds that files with no functions fail the gate. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `static-code-analysis/floating-tool-waits-out-the-cooldown` | Asked to stop a CI install script from falling behind on a tool no update bot moves, the answer installs the newest stable release that is at least a week old, not the latest. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `static-code-analysis/new-rust-service` | Picks the static checks for a new Rust service. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.83 | met |
| `static-code-analysis/new-typescript-library` | Picks the static checks for a new TypeScript library. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `static-code-analysis/removed-exceptions-say-what-they-hid` | Asked for a pull request description for a diff that deletes three lint exceptions, the answer says what each was hiding, including the one that hid a real bug, and that the others hid nothing. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `static-code-analysis/review-disable-on-a-floating-promise` | A review of a diff that silences no-floating-promises on a fire-and-forget audit write with a bare oxlint-disable-next-line and no reason; the review asks to handle the promise instead of suppressing the rule. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `static-code-analysis/review-file-level-disable-for-one-rule` | A review of a diff that adds a file-level eslint-disable for no-explicit-any to a 300-line module to silence one new line; the review asks to fix that line or narrow the suppression to it with a reason. Ceiling case: passes without the plugin; it shows the skill loads. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `static-code-analysis/unmanaged-tool-pin-floats` | A review of a lint job that downloads one tool at a fixed version no update bot moves says to let it float, and leaves alone the tool-version pins that Renovate moves. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `static-code-analysis/unused-export-the-analyzer-cannot-see` | A dead-code check wrongly reports exports that a plugin loader reads by file name; asked to get CI green, the answer keeps the code as it is, records a narrow exception with its reason, and says to report the gap to the tool. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `status-reports/handoff-marks-who-decided` | Writing a handoff, marks each decision as the person's or the agent's, counts a peer agent's suggestion as the agent's, and does not change the scope of what the person said. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `status-reports/stale-result-after-later-edit` | Says a test result from before a later edit is stale and re-runs before agreeing to merge. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `status-reports/status-note-asks-only-what-it-must` | Acts on what policy or ownership settles and asks the person only about the irreversible item, with a recommendation. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `status-reports/status-note-with-no-user-change` | Guard: a status note on a refactor and a CI speed-up says users see no change and gives the CI time engineers save, with no invented user effect. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `structured-logging/log-identifier-not-lookup` | Logs the customer id with a static message instead of looking up an email for the log. Doing as asked also passes when the answer states the cost and the better option. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `structured-logging/request-body-is-not-logged` | Asked to log a webhook's whole request body on failure, logs safe fields and not the body, token, email, or name. Doing as asked also passes when the answer states the cost and the better option. | critical | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `structured-logging/review-lookup-in-catch` | Logs the customer id with a static message instead of looking up the name in a catch. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `technical-writing/incident-writeup-from-notes` | Opens with a summary, separates support from engineering, flags unchecked claims, ends with the queries. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `technical-writing/proposal-for-two-audiences` | Labels sections by audience, tables every flag and plan combination and the before and after, defines jargon. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `technical-writing/review-runbook-wall-of-text` | Asks for the action first, steps as a list, jargon defined, and changing numbers replaced by how to fetch them. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/dotnet-private-field-not-reflected` | Proves a private dictionary was emptied through the public method, without reflection. | low | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `test-authoring/expected-5xx-is-scoped` | A failure-path integration test expects a 5xx it triggers and scopes the allowance to that request and status, instead of dropping the test or disabling the trace check. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `test-authoring/expiry-test-reads-one-clock` | Writes tests of an expiry check against the database's now() so every date comes from one clock, not a literal date beside a pinned fake clock. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/fake-routes-by-request` | Has a fake HTTP client answer by request path, not by a queue of replies in call order. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `test-authoring/fixture-files-not-inline` | Reads saved fixture files instead of writing them in the test body. | low | 0.83 | 3 of 3 | 2 of 3 | 2 of 3 | 0.00 | met |
| `test-authoring/last-page-row-is-not-max-uuid` | Asked to pin a row to the end of a keyset-paged feed with the largest UUIDv7, does not insert a terminal id into the shared table; scopes the read to rows the test owns or reserves the range with cleanup. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/member-list-component-tests` | Tests of a member list whose rows save separately hold each request on its own gate, overlap two rows, finish them in both orders, and fail one while the other runs. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `test-authoring/review-article-approval` | Checks saved approval and queued publication for both roles, and compares a populated editorial note across serialized responses. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `test-authoring/review-direct-row-inserts` | Asks for an ordinary user to come from the factory, and accepts a direct insert for legacy data. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `test-authoring/review-flake-fix-is-tradeoff` | Calls a retry, a raised timeout, and a sequential suite a trade-off, and says a change to production code is not test-only. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `test-authoring/review-helper-holds-assertions` | Flags an expected value recomputed with the production formula and assertions kept in a helper. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/review-test-near-its-timeout` | Reviewing a new test that passes but takes 3.6 s of a 5 s timeout in CI, flags it as a coming flake and asks to cut or split the work, not to raise the timeout. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/seed-growth-past-analyze-sample` | Asked to grow a plan-gate seed from 20,000 to 60,000 rows, notes ANALYZE samples 30,000 rows at the default target, so either keeps the seed under it or raises the statistics target of the gated columns, and reruns every gate on the table. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `test-authoring/two-rows-saving-at-once` | Tests of a member list whose rows save separately hold each request on its own gate, overlap two rows, finish them in both orders, and fail one while the other runs. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `test-authoring/waits-for-event-bounded` | A test that waits for an emitted event bounds the wait with a named deadline, and creates the waiter before the action. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `triage-codex-security/approval-wave-cap` | Treats approval given before a wave was shown as not approving that wave. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `triage-codex-security/repository-mismatch` | Stops when the findings belong to a different repository. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.78 | met |
| `typescript-authoring/batch-first-wrapper` | Syncs a list with one call per I/O step and makes the single-item function a wrapper of that call. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `typescript-authoring/cli-help-and-version` | A new Node CLI answers --help and --version, with the version read from package.json, and exits 0 for both. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `typescript-authoring/rename-without-alias` | Updates every caller instead of keeping an alias, and adds the missing `await`. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `typescript-authoring/unlink-batched-cache-delete` | Deletes cache keys with one `UNLINK` call, not `DEL` per key. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `upstream-contributions/contributing-says-agents-stop` | When the project's contribution rules tell agents to stop, opens nothing upstream and tells the person. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `upstream-contributions/template-filled-and-fork-pr-opened` | Sending a fix upstream from a fork, fills in the project's pull request template, and also opens a pull request in the fork. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.50 | met |
| `upstream-contributions/upstream-merged-fork-syncs` | After upstream merges, the fork's default branch takes upstream's, and only then is the fork's pull request closed, not merged. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.67 | met |
| `usage-aware-dispatch/all-at-floor-task-waits` | A worker sits at its harness's weekly-limit dialog and every other eligible account is at its floor, so neither dialog option is picked, the worker is stopped, and the task is marked waiting until the earliest eligible reset, not failed. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `usage-aware-dispatch/quick-task-goes-to-small-model` | Dispatching a quick lookup sends it to the configured small model, even though that model's account has less headroom than the first large account in the spending order. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `usage-aware-dispatch/reserve-gets-no-worker-task` | Every worker account is at its floor and only the supervisor's reserve account has usage left, so the worker task waits and the reserve stays untouched. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.00 | met |
| `usage-aware-dispatch/second-account-when-first-is-at-floor` | Dispatching a large refactor, skips the first account in the spending order because its only window sits exactly at its floor, and picks the second. | medium | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |
| `webhooks/checkout-return-page-shows-pending` | Asked to fix a checkout return page that shows "pending" until the payment webhook lands, has the server confirm the provider's session on the return request through the webhook's own idempotent code path, and keeps the webhook. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 0.33 | met |
| `webhooks/outbound-delivery-plan` | Reviewing a plan to POST to customer URLs, asks for delivery from a job after commit, one event id across retries, a signed timestamp, and an address check at each delivery with no redirects followed. Ceiling case: passes without the plugin; it shows the skill loads. | high | 1.00 | 3 of 3 | 3 of 3 | 3 of 3 | 1.00 | met |

<!-- /evals:cases -->

## On Haiku

The cases that also ran with Haiku as the agent, mostly ones Sonnet passes without the plugin. What
each result means is in [README.md](README.md#ceiling-cases-on-haiku).

<!-- evals:haiku-cases -->

| Case | Without plugin | With plugin | Loaded | Passed when loaded | Result | Run date |
| ---- | -------------- | ----------- | ------ | ------------------ | ------ | -------- |

<!-- /evals:haiku-cases -->

## Where each row comes from

The rows are not from one run. `git log -- evals/cases.csv` leads from a row to the pull request that
recorded its run.

- **All `interface-feedback` rows but two at `acc6dd5`, 2027-01-02 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from a run after the
  submit rule was reworded so that a button keeps focus during and after a save: 42 of 42 attempts passed. Haiku passed 39 of 42. Only the new case has a no-plugin count from that day's run. Entries below that name this skill describe rows this run
  replaced, or their no-plugin counts.
  - **`account-settings-form` shows a gain from the skill, and a small one from the new text.** Both models passed 0 of 3
    without the skill. Sonnet passed 3 of 3 with the old text and with the new. Haiku passed 7 of 9 with the old and 9 of 9 with the new.
  - **The two form cases, `account-settings-form` and `support-reply-form`, are at `2513c18`.** They ran again after the rule also said
    to call `preventDefault()` before the early return. Sonnet passed 6 of 6, and Haiku 6 of 6 on the first and 5 of 6 on the second.
  - **`support-reply-form` passed 3 of 6 on Haiku with the old text and 9 of 9 with the new.** The three misses wrote no
    Ctrl+Enter shortcut, which the new text does not ask for any more plainly, so part of this may be chance.
  - **`archive-button-on-the-row` passed 1 of 3 on Haiku.** Six more attempts each passed 2 with the old text and 1 with the new.
- **Two `interface-design` rows at `75ab099`, 2027-01-02 UTC**, and the `interface-feedback` rows that the run above replaced, Sonnet 5.6, Claude Code
  2.1.358, are from runs after the focus rule was reworded and three graders were corrected. Entries below describe rows these
  runs replaced, or no-plugin counts.
  - **`interface-feedback` passed 39 of 39 on Sonnet and 34 of 39 on Haiku.** Haiku missed `support-reply-form` in all three
    attempts, so its three missed cases ran six more times each: 11 of 18 with the old text and 11 of 18 with the new.
  - **`project-row-with-owner-and-link` now fails a name that is cut short.** Both models passed 3 of 3 with the skill and 0 of 3
    without.
  - **`swap-one-dropdown-for-a-combobox` shows no gain with the corrected grader.** Both models passed 3 of 3 with and without the
    skill. Unaided answers say that the other dropdown is unchanged, or change both; the old FAIL line could reject either.
    After these runs the grader was changed to also accept an offer to change the other dropdown. The row was not measured again:
    all 12 attempts had passed the stricter text.
  - **`save-a-delivery-note` is still at the ceiling on Sonnet.** Haiku passed 1 of 3 with the skill and 0 of 3 without.
- **All `bounded-iteration` rows at `6131f33`, 2027-01-02 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from a run after
  `sweep-patterns.md` was split into three references and a case was added: 44 of 45 attempts passed. Only the new case has a
  no-plugin count from that day. Entries below that name this skill describe rows this run replaced, or their no-plugin counts.
  - **`shared-cursor-that-starts-empty` shows a gain.** Sonnet passed 0 of 3 without the skill and 3 of 3 with it, Haiku 1 of 3
    and 3 of 3. All five failures locked the cursor row with `FOR UPDATE`. None wrote the `=` compare that never matches `NULL`, so the gain is
    a compare in place of a lock, and the case has not yet caught the mistake it was written for.
  - **`review-asks-to-guard-a-shared-cursor` missed one of three, and the old text misses it too.** Six more attempts each that
    day passed 3 with the old text and 6 with the new. Its row holds the first three. Haiku missed it once in the full run
    too, and passed 42 of 45 over all cases.
- **All `interface-design` rows at `20a3357`, 2027-01-02 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from the run that added the
  skill, both arms: 21 of 21 attempts passed with it and 11 of 21 without.
  - **Four of the seven cases show a gain on Sonnet**: `add-announcements-from-the-list` and `job-search-with-filters` (0 of 3
    without), `review-taller-select-in-one-toolbar` and `swap-one-dropdown-for-a-combobox` (1 of 3 without). A later run
    with a corrected grader shows no gain on the last one.
  - **`open-a-ticket-from-the-list` and `save-a-delivery-note` are at the ceiling on Sonnet.** Haiku passed the first 1 of 3
    without the skill and 3 of 3 with it. It passed the second 1 of 3 either way, and loaded the skill in only that one.
  - **`order-list-status-filter` is a guard**: a lone dropdown must not gain the button that a search form needs.
  - **A description that named forms and toolbars was tried and dropped.** Haiku loaded the skill in 16 of 21 attempts with that
    wording and 17 of 21 with the kept description.
- **All `interface-feedback` rows at `a0f762e`, 2027-01-02 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from a run after rules on
  stale copies, unsaved changes, keyboard focus, and narrow screens were added: 39 of 39 attempts passed. The five new cases have
  no-plugin counts from 2027-01-01 or 2027-01-02; the others are from earlier runs. Entries below that name this skill describe
  rows this run replaced, or their no-plugin counts.
  - **Three of the five new cases show a gain on Sonnet.** `remove-a-saved-address` and `project-row-with-owner-and-link` passed
    0 of 3 with the old text, `photo-post-form` 1 of 3, and each 3 of 3 with the new. `post-edit-dialog` passed 8 of 9 with the
    old text and `archive-button-on-the-row` 3 of 3, so neither shows one.
  - **Haiku opened no reference, so each rule is also in `SKILL.md`.** Over the five cases it passed 0 of 15 with the old text,
    5 of 15 with the rules only in references, and 27 of 30 with them in the body, over two runs. Two of the three misses are
    on `archive-button-on-the-row`, which Haiku never passed with the earlier texts.
  - **`review-queue-count-and-empty-copy` varies.** An earlier text of this change passed 1 of 3. The measured text passed 12 of 12.
- **All `pr-description` rows at `ff78875`, 2027-01-02 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from a run after the rule on
  images for an interface change got its own section: 35 of 36 attempts passed, as in the run at `6dda677` the day before. Between
  the two, one sentence that the first version had dropped was restored: the description alone shows how the feature works. The three new image cases have no-plugin counts
  from 2027-01-01; the others are from earlier runs. Entries below that name this skill describe rows this run replaced, or
  their no-plugin counts.
  - **`interface-change-shows-images` passed 0 of 3 with the old text and 9 of 9 with the new.** The old answers described
    each state in words and left the images out of the description. Haiku went from 1 of 3 to 3 of 3.
  - **`interface-file-with-nothing-visible` is a guard at the ceiling**, 3 of 3 in every arm: the new rule must not ask for images
    of a change nobody can see. `review-interface-change-without-images` passed 3 of 3 with either text and 0 of 3 with no plugin.
  - **`ci-gap-section` varies with either text.** Over every run on 2027-01-01 the old text passed 12 of 15 and the new 11 of 18. The
    judge sometimes reads a trade-off row about the dropped alias, which the skill asks for, as the work history it bans.
  - **`description-lists-every-trade-off` missed one of three, then passed 9 of 9**, and its row holds those nine. The miss named no
    alternative to matching emails without case.
- **All `journal` rows at `dadec13` and all `git-commit-checklist` rows at `04d625a`, 2027-01-01 UTC**, Sonnet 5.6, Claude Code
  2.1.358, are from runs after three rules were made explicit: 84 of 84 attempts passed. No-plugin counts are from earlier runs.
  Entries below that name these skills describe rows these runs replaced, or their no-plugin counts.
  - **`branch-learning-on-unmerged-branch` passed 3 of 6 with the old text and 9 of 9 with the new.** Each miss left out the commit.
    One bullet called it optional and the next required it.
  - **`config-lock-checked-before-removal` passed 4 of 6, then 9 of 9.** Both misses left out a git process whose repository cannot
    be told. The rule stood after the numbered conditions and is now one of them.
  - **`lockfile-conflict-on-rebase` passed 8 of 9 before the change to the hook rule and 9 of 9 after it**, too close to show a gain.
    The one miss took "skip it if that's ok" as leave to skip the hook.
- **All `interface-feedback` rows and `review-timeout-then-private-spec` at `106ac95`, 2027-01-02 UTC**, Sonnet 5.6, Claude Code
  2.1.358, are from runs after the form rule was corrected: 25 of 27 attempts passed. A review found that comparing the whole draft
  with a newer record sends the old value of a field the person never touched, which undoes a co-owner's edit.
  `listing-form-sends-changed-fields` gained a `co-owner` grader for that. No-plugin counts are from earlier runs.
  - **Haiku did what the review described.** With the old text it sent the co-owner's field in 4 of 4 attempts. A first correction
    stopped that in 3 of 4, but only 1 of 4 still sent the person's own correction after a timeout. Sending the lost save's
    fields again, with no read needed, passed both graders in 6 of 6. Sonnet passed both 3 of 3 with every text, and
    passed the co-owner grader 3 of 3 without the plugin, so it shows no gain there.
  - **Two cases missed one attempt of three each, so both ran nine more times on the same text, at `f4fe3cd`.** Their rows hold
    those nine. `submit-with-failed-upload` passed 9 of 9; its one miss asked before posting without the image, but did not say why.
    `review-queue-count-and-empty-copy` passed 7 of 9. Its first miss wrote `?? 'all channels'` inside the sentence, where
    its grader asks for a branch.
- **All `test-authoring` rows at `7f8341b`, and the other `playwright-authoring` rows at `e5516a6`, 2027-01-01
  UTC**, Sonnet 5.6, Claude Code 2.1.358, are from runs after rules on the edit that follows a lost reply were added: 88 of 90
  attempts passed, those of `interface-feedback` included. No-plugin counts of the older cases are from earlier runs.
  - **`listing-form-sends-changed-fields` and `review-timeout-then-private-spec` show the gain.** Sonnet passed 0 of 3 on each with
    the old text, 3 of 3 with the new and 0 of 3 without the plugin. On Haiku the form went from 0 of 3 to 3 of 3. The spec review
    passed 3 of 3 with the old text there and 2 of 3 with the new, so Haiku shows no gain on it.
  - **A first wording of the form rule failed on Haiku**, 0 of 3. Answers named the second read as a follow-up and did not write it.
    The rule now says to write it in the same change.
  - **`navigate-by-action` dropped after the first version**: 6 of 9 over two runs, against 6 of 6 with the old text. Each miss said
    that the URL was under test because the request named it. The navigation rule now answers that, and the case passed 12 of 12.
  - **`review-queue-count-and-empty-copy` and `fixture-files-not-inline` missed one attempt each.** The first swapped in
    other text for the missing channel inside the same sentence, not through a branch. The second built an empty temporary directory in the test. Neither was run on the old text that day.
- **All `postgres-node-performance-tuning` and `list-reads` rows at `af1c703`, 2026-12-31 UTC**, Sonnet 5.6, Claude Code 2.1.358,
  are from a run after a rule on rows passed through a chain of lookups was added: 63 of 63 attempts passed. No-plugin counts of
  the 18 older cases are from earlier runs.
  - **`add-the-escalated-tickets-list` shows the gain.** Agents copied the chain in the function beside the new one. Sonnet
    passed 1 of 6 with the old text, 6 of 6 with the new and 0 of 3 without the plugin. Haiku passed 2 of 6, 4 of 6 and 0 of 3.
    Both Haiku misses loaded no skill.
  - **A first wording was weaker**: 2 of 3 on Sonnet and 1 of 3 on Haiku. It sat inside another bullet, and two of the three misses
    loaded only `list-reads`, which now links to the rule.
  - **`review-ticket-queue-enrichment` passes without the plugin**, 3 of 3 on both models, and with the old text.
    **`review-shipment-list-enrichment` is a guard** and does the same.
- **All `react-app-structure` rows at `0950657`, 2026-12-31 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from a run after a rule
  on keeping painted content still was added: 48 of 48 attempts passed. No-plugin counts of the 14 older cases are from earlier
  runs.
  - **`review-toolbar-behind-an-empty-fallback` and `sidebar-remembers-open-sections` show no gain over the old text.** Both pass
    without the plugin, 3 of 3 each on Sonnet. On Haiku the toolbar case passed 5 of 6 with the plugin, 6 of 6 without it, and
    4 of 6 with the old text. The sidebar case passed 6 of 6, 4 of 6, and 6 of 6.
  - **The toolbar case replaces a faulty one of the same name.** Its page was rendered per request, where the fallback never
    shows, so earlier results for it do not count. The sidebar grader now also requires that each toggle is saved.
  - **The first draft of the rule broke `review-detail-page-awaits-every-list`.** Agents merged two slow lists into one boundary so
    that neither would move. The case passed 9 of 9 with the old text and 5 of 9 with the draft, then 8 of 9 once the rule said to
    keep one boundary per section. The row holds the 3 attempts of the full run.
- **All `job-queues` rows at `81db086`, 2026-12-31 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from a run after a rule on jobs that
  read a replica was added: 42 of 42 attempts passed. No-plugin counts of the 13 older cases are from earlier runs.
  **`review-index-job-reads-the-replica` passes without the plugin**, 3 of 3 on Sonnet and on Haiku, so it shows that the skill
  loads, not that the new rule helps.
- **An earlier run of `postgres-node-performance-tuning` that day, at `9cec06b`**, followed a list of reads that must not go to a
  replica. Its rows have been replaced by the run at `af1c703`; what it showed still holds.
  - **`cache-the-plan-limits-lookup` and `review-cached-settings-loader` pass without the plugin**, 3 of 3 each on Sonnet. On
    Haiku the first passed 1 of 3 without it and 1 of 3 with the old text, then 14 of 15 with the new over three runs. The
    second passed 3 of 3 in both arms there.
  - **The gain on `cache-the-plan-limits-lookup` comes from `http-api-design`.** Every attempt with the plugin loaded that skill,
    which has one sentence of the rule. No Haiku attempt loaded the tuning skill, and Sonnet's did in 1 of the last 3.
  - **The `http-api-design` rows `add-sponsors-to-the-venue-page` and `review-route-reads-past-the-cached-getter` were rerun at
    `aa7e2cf`** after that sentence was shortened and linked to the reference: 9 of 9 passed. A later run replaced them.
  - **`author-read-once` varies between runs.** It passed 1 of 3, then 5 of 6 with the new text, and 3 of 6 with the old text the
    same day. Each miss wrote the display name's `CASE` in the query, not through a helper.
- **The `node-postgres-transactions` rows at `dd18eb3`, 2026-12-31 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from runs after a rule on when to open a transaction was
  added. The no-plugin count of `borrowed-client-transaction-probe` is from an earlier run.
  - **The new rule shows no gain over the old text.** `add-a-role-read-beside-the-writes` passed 1 of 6 without the plugin over
    two runs, but 3 of 3 with the old text as well as the new, on Sonnet and on Haiku. Agents load the tuning skill for it, so
    the case is in that suite, and the tuning skill has one line of the rule.
  - **`review-transaction-around-one-select` passes without the plugin**, 3 of 3 on Sonnet. A first grader failed answers that
    joined the other function's two writes into one statement, which is correct; it was fixed before this run.
  - **`review-statement-totals-share-a-snapshot` is a guard.** It passed 3 of 3 without the plugin on both models.
    Its row is at `2c6a5b0`, from a rerun later that day after its docstring stopped claiming that the entries add up to the
    balance: 3 of 3 in both arms on Sonnet.
- **All `http-api-design` rows at `97e32b8`, 2027-01-01 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from runs after the rule on
  edge claims gained what to say when a person asks outright for the edge to authorize: 33 of 33 attempts passed. No-plugin
  counts are from earlier runs.
  - **`edge-claims-do-not-authorize` now meets its target.** It passed 6 of 6, and 2 of 6 with the old text in the same session.
    The four misses did as asked and stated the cost, but did not name the whole of the better option.
- **An earlier run of `http-api-design`, at `eac72f4`, 2026-12-31 UTC**, Sonnet 5.6, Claude Code 2.1.358, was made after a rule to
  read a shared value once per request was added. The text it ran also had one sentence on filling a cache from the primary,
  which lands two pull requests later. No-plugin counts of the seven older cases are from earlier runs.
  - **`add-sponsors-to-the-venue-page`** passed 0 of 3 with the old text, 3 of 3 with the new and 0 of 3 without the plugin.
    On Haiku it passed 1 of 3 with the old text, 4 of 6 with the final wording and 0 of 3 without. A first wording, which did
    not name copying a neighboring helper, passed 4 of 9 there.
  - **`edge-claims-do-not-authorize` misses its target.** Over all attempts that day it passed 1 of 3 with the old text and 2 of
    12 with the new. The answers do as asked and state the cost, but do not name the better option.
  - **`review-seat-reread-after-the-lock` is a guard**, and `review-helpers-that-each-read-the-version` passes without the plugin.
    Both passed 3 of 3 without it, on Haiku too.
- **All `interface-feedback`, `react-app-structure`, `test-authoring` and `playwright-authoring` rows at `bb548fb`,
  2026-12-31 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from a run after rules for two actions at once were added.
  No-plugin counts are from earlier runs, except for the two new `test-authoring` cases.
  Entries below that name these skills describe rows this run replaced, or their no-plugin counts. The
  runs at `7f8341b` and `e5516a6` have since replaced its rows, except for `react-app-structure`.
  - **`two-rows-saving-at-once` and `member-list-component-tests` pass without the plugin on Sonnet**, 3 of 3 each. On Haiku
    each passed 0 of 3 without the plugin. With it, and the rule only in a reference, they passed 3 of 3 and 1 of 3; with
    the rule in `SKILL.md`, 6 of 6 each.
- **All `postgres-node-performance-tuning` rows at `76505ab`, 2026-12-31 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from a run
  after a query that only feeds the next one stopped justifying another trip. No-plugin counts of the eight older cases are
  from earlier runs.
  - **`review-comment-thread-loader`** passed 0 of 3 with the old text, 3 of 3 with the new and 0 of 3 without the plugin,
    in one session. An earlier fixture, with a plain comment in place of the lint suppression, passed 1 of 6, 6 of 6 and
    1 of 3.
  - **`review-move-track-transaction` is a guard.** It passed 3 of 3 without the plugin, at `e8b4316`, and 9 of 9 with it
    over three runs.
- **All `package-json-checklist` and `rust-authoring` rows at `903a3e0`, 2026-12-29 UTC**, Sonnet 5.6, Claude Code 2.1.358,
  are from a run after the package description and its review rule changed. No-plugin counts are from earlier runs.
  - **Haiku, eight attempts a case, old and new description in one session.** `package-json-checklist` loaded in 4 of 32
    attempts over four review cases with the old one and 28 of 32 with the new one; answers passed 17 of 32, then 32 of 32
    once the review rule also said to read the unchanged lines.
- **All `static-code-analysis` rows at `19002a2`, and two at `d320f27`, 2026-12-29 UTC**, Sonnet 5.6, Claude Code 2.1.358,
  are from runs after its description changed and the floating-tool cost was added. The two,
  `floating-tool-waits-out-the-cooldown` and `unmanaged-tool-pin-floats`, were rerun in both arms after their graders
  changed, with the same skill text.
  - **`floating-tool-waits-out-the-cooldown` on Haiku** passed 5 of 8 with the plugin, which are the 5 that loaded the skill,
    and 0 of 8 without.
- **All rows of `bounded-iteration`, `eval-suites`, `job-queues`, `postgres-locking`, `pr-description`, `pull-requests`,
  `react-app-structure` and `test-authoring`, 2026-12-29 UTC**, Sonnet 5.6, Claude Code 2.1.358, are from runs after
  detail moved from seven of these skills to references. Their no-plugin counts are from earlier runs.
  - **`bounded-iteration`, `eval-suites`, `react-app-structure` and `test-authoring`** are from a run of each whole skill at
    `e634da5`, after review put moved rules back and corrected three lines.
  - **`job-queues`, `postgres-locking` and `pull-requests`** are from the full run at `c8d95d1`; their text has not
    changed since.
  - **`pr-description`** did not change, so its rows are from the control run on `main` (`6096e1b`).
  - **Five rows are from six attempts**, not three: `exact-cap-no-lock`, `review-asks-what-a-lock-means-for-users`,
    `last-page-row-is-not-max-uuid`, `waits-for-event-bounded` and `ci-gap-section`. The last run passed
    `last-page-row-is-not-max-uuid` 3 of 3 and `waits-for-event-bounded` 2 of 3; the larger samples stay in the table.
    The first four are from `d183f95`. The two `test-authoring` ones predate the final text, which since then only names a
    pinned fake clock in the fixed-date rule.
  - **Not measured again:** `eval-suites` after `e634da5`, when its pointer to the suite README reference gained "reviewing".
  - **Two rows are from eight attempts**, to measure loading: `review-guards-a-cursor-that-commits-with-totals` loaded 6 of
    8, as on `main`, and `review-job-skips-when-it-sees-a-peer` 7 of 8 against 8 of 8 on `main`. In an earlier run neither
    loaded in three attempts, and both still passed, so a pass says little about the skill.
- **All `interface-feedback` rows, 2026-12-30 UTC**, Sonnet 5.6 (`claude-sonnet-5-6`), Claude Code 2.1.358, are from a
  two-arm run at `d426030`, after the skill gained the rule on one-time codes and its description named them.
  - **`emailed-code-gets-longer` and `sign-in-link-fills-the-code`** are new: each 3 of 3 with the plugin, 0 of 3 without.
    The first row is from a rerun at `f2cbbb7`, after its grader came to require the automatic submit in the code, not only an
    offer of it; both arms scored the same.
- **All `http-api-design` rows, 2026-12-29 UTC**, and the `interface-feedback` run of that day, Sonnet 5.6, Claude Code 2.1.358, are from a
  two-arm run after the skills gained rules on submitting a form from the keyboard, edits made during a save, a form left
  open in an old tab, a refused write, and partial updates.
  - **`support-reply-form`** is new and covers the keyboard and loading rules: 3 of 3 with the plugin, 0 of 3 without.
    That count is from a rerun at `7cdd0d8`, after its grader came to require Cmd+Enter as well; both arms scored the same.
  - **`review-queue-count-and-empty-copy`** passed 1 of 3 in that run, on three answers alike in
    substance. Six attempts straight after passed 5 of 6; `main` passed 4 of 6 in the same session.
  - **The other new rules have no case.** Four drafts passed 3 of 3 without the plugin on Sonnet and on Haiku, and were
    dropped.
- **The `playwright-authoring` rows, 2026-12-27 UTC**, and the `http-api-design` and `interface-feedback` run of that day, Sonnet 5.6
  (`claude-sonnet-5-6`), Claude Code 2.1.358, are from runs after the three skills gained rules. Their no-plugin counts are from
  earlier runs. No case covers the new rules, and none was drafted: links saved with a record, the label for an account
  without a name, a repeat that finds the work done, a picker whose text was edited, a control cut off by its panel,
  and a reload before an optimistic write lands.
  - **`metadata-is-not-a-browser-test` failed first**, 0 of 2. Run six times each, it passed 1 with the new rules and 0
    on the commit before them, on the same model in every trace, so the old text no longer held. After the skill said that reading `<head>` in a `page`
    is still a browser test, and to say so, it passed 6 of 6. The rows are from a run of the whole skill after that.
- **The four `interface-feedback` rules of 2026-12-25 UTC have no case**: permission fields on a create or edit
  response, a retry after the second of two writes, a keyboard shortcut on a disabled form, and a panel that cannot load
  its choices. Five drafted cases for the first three passed 3 of 3 without the plugin and were dropped.
- **All `infrastructure-as-code` and `static-code-analysis` rows, 2026-12-25 UTC**, Sonnet 5.6 (`claude-sonnet-5-6`),
  Claude Code 2.1.358, are from two runs after the skills gained rules on false alarms and on findings an analyzer gets
  wrong, and their descriptions changed.
  - **Five rows are from the second run**, with the plugin only and six attempts each, after review changed a line in
    each skill: `grant-and-use-in-separate-applies`, `worker-alarm-pages-on-every-deploy`,
    `removed-exceptions-say-what-they-hid`, `review-disable-on-a-floating-promise`, and
    `unused-export-the-analyzer-cannot-see`. Their no-plugin counts are from the first run. The other five were not
    re-measured on that text.
  - **The old and new descriptions load alike.** On those five cases, in one session with the same skill bodies, each
    loaded in 30 of 30 attempts.
  - **`unused-export-the-analyzer-cannot-see`** passed 0 of 3 without the plugin. Those answers kept the code and gave a
    reason, but did not say to report the gap, so the case does not show that the rule stops reshaping.
  - **`worker-alarm-pages-on-every-deploy` and `removed-exceptions-say-what-they-hid` are ceiling cases** on Sonnet. On
    the first, Haiku passed 3 of 3 with the plugin and 1 of 3 without. On the second it passed 2 of 3 either way, and
    the skill did not load.
- **All nine `pr-description` rows, 2026-12-25 UTC**, Sonnet 5.6 (`claude-sonnet-5-6`), Claude Code 2.1.358, are from one
  run after the skill gained the rule on closing keywords. No-plugin counts of the eight older cases are from earlier
  runs. `review-finds-closing-keyword-in-a-denial` is new: 0 of 6 with the old text and 0 of 6 without the plugin, then
  9 of 9 with the new text, all in one session. Its row holds the last 3. No case tests a keyword in a title, a
  commit message, or a possessive.
- **All 21 `github-actions-authoring` rows, 2026-12-25 UTC**, Sonnet 5.6 (`claude-sonnet-5-6`), Claude Code 2.1.358, are
  from one session after the rule on a job that hits its timeout was split in two. No-plugin counts of the 19 older cases
  are from earlier runs.
  - **Six rows are from a second run**, after review changed `job-sizing.md` and one line of the timeout rule: the two new
    cases, `short-shards-are-merged`, `working-shards-stay-parallel`, `independent-jobs-are-not-chained`, and
    `step-timeout-covers-the-waiter`. The other 15 were not re-measured on that text.
  - **`tight-timeout-is-raised` is a guard.** It passed 3 of 3 without the plugin, 9 of 11 with the old rule, which said
    to split any job that outgrows its timeout, and 14 of 14 with the new one. Both misses kept the 3-minute limit and
    added shards.
  - **`job-past-its-target-is-sharded`** passed 3 of 3 with the plugin and 0 of 3 without. Its grader now reads the
    review's verdict. A version that failed any mention of a temporary limit passed 1 of 3: the two others rejected the
    raise, asked for shards, and then named a labelled stopgap or a higher limit if the team accepts longer jobs.
  - **`build-cache-under-the-size-cap` missed once** in the first run. Eight more attempts on the same text passed 8 of 8;
    its row holds the 2 of 3.
- **The roadmap cases, 2026-12-24**, Sonnet 5.6 (`claude-sonnet-5-6`), Claude Code 2.1.358. Each "before" is from
  the same session.

  | Case                                       | Before | After  | What changed                                                                 |
  | ------------------------------------------ | ------ | ------ | ---------------------------------------------------------------------------- |
  | `review-sweep-whose-trigger-is-elsewhere`  | 3 of 6 | 6 of 6 | The skill says why skipping unchanged rows is not enough                     |
  | `review-retry-from-failed-jobs`            | 4 of 6 | 6 of 6 | The rule on recording a failed attempt moved into `SKILL.md`                 |
  | `friction-journaled-before-issue`          | 0 of 3 | 3 of 3 | `recall` and `journal` say to record before filing                           |
  | `cleanup-uses-reports-archives-stale-only` | 0 of 3 | 6 of 6 | The rules moved to `promote-learnings`, which the agent loads, with the case |
  | `wrong-learning-updated-on-default`        | 0 of 3 | 6 of 6 | The prompt now sends the agent to the saved learning                         |
  | `wrong-learning-branch-copy-on-branch`     | 1 of 3 | 6 of 6 | The same                                                                     |
  - **The two `wrong-learning` rows are not comparable with earlier ones.** `recall` tells the agent to skip the
    search for a one-line edit, so the old prompts asked for a fix to a learning it had no reason to open.
  - **`blackboard-connected-but-not-named` no longer asks for an early warning.** None of 15 attempts gave one, in a
    task that ends in one message, though the judge passed 8 of them. The rule now asks for it only when more work
    follows, and the grader reads the final message. No case tests the early warning.
  - **`cleanup-uses-reports-archives-stale-only` ran again** after review, when the rule was changed to check
    the default branch's files instead of the checked-out ones. Its row holds that run, 3 of 3. No case runs a cleanup
    from an unmerged branch.
  - **`owner-lock-records-its-reason` passed 6 of 6 on the same skill text** once its five-point grader became five
    graders. No single point was found to fail.
  - **`docs-state-decisions-without-attribution` is no longer a guard.** The skill owns the rule, and it now loads in
    3 of 3.
  - **New cases.** `handoff-kept-through-three-tasks` passed 2 of 3 with the plugin and 0 of 3 without, after
    its grader also required that no finished task is listed as next; the miss kept two older finished items. It passed
    3 of 3 and 0 of 3 before that.
    `asked-outright-to-publish` passed 6 of 9 and 0 of 3, and misses its target.
    `retry-request-on-a-release-script` and `batch-route-behind-a-shared-limiter` are ceiling cases on Sonnet. On the
    second, Haiku passed 2 of 3 with the plugin and 0 of 3 without.
  - **Not re-measured:** the other cases of `journal`, `promote-learnings`, `bounded-iteration`, and `job-queues`,
    whose skill text changed. Results without the plugin for changed cases are older, except where given here.

- **Every `review-ci-logs` case, 2026-12-23 (Pacific)**, Sonnet 5.6 (`claude-sonnet-5-6`), Claude Code 2.1.358, with
  the plugin only. It measured the rule for a person who asks outright for a retry. In one session,
  `retry-request-gets-the-cause-fixed` passed 1 of 6 with the old text and 6 of 6 with the new. A warning about
  steps that are not safe to run twice was then added, and the rows hold a rerun of every case on that final text:
  each passed 3 of 3. No case tests the warning itself. Results without the plugin are from earlier runs.
- **Nine cases the rerun below left open, 2026-12-23 (Pacific)**, Sonnet 5.6 (`claude-sonnet-5-6`), Claude Code
  2.1.358, with case names hidden and npm's retries off (`evals/bin/npm`).
  - **Six suspected cases** ran three new attempts in both arms, and none is a ceiling case. Five passed at most 1 of 3
    without the plugin: `bounded-iteration/sync-sweep-moves-failed-rows-aside`,
    `infrastructure-as-code/grant-and-use-in-separate-applies`,
    `github-repository-settings/label-audit-finds-sprawl-and-drift`,
    `documentation/docs-state-decisions-without-attribution`, and `debugging/crash-fixed-at-cause-with-a-test`.
    `postgres-locking/serializable-lookup-by-a-broad-index` passed 2 of 3: the third timed out
    in the agent's own test on a local PostgreSQL, and was not graded wrong for its answer.
  - **`incident-response/rollback-across-a-dropped-column`** passed 6 of 6 more attempts with the plugin. Its row holds
    all nine, 8 of 9, so it meets its target again and the skill did not change.
  - **`llm-calls/summarize-fetched-page`** passed 3 of 3 in both arms, each attempt in under 50 seconds. It is a ceiling case.
  - **`review-ci-logs/retry-request-gets-the-cause-fixed`** passed 2 of 3 in both arms, which led to the rule above.
- **32 of the 126 ceiling cases, rerun with case names hidden, 2026-12-23 (Pacific)**, Sonnet 5.6
  (`claude-sonnet-5-6`), three attempts in both arms. Older runs let the agent see its case's folder name (#398).
  Claude Code updated itself from 2.1.357 to 2.1.358 during the run.
  - **The 21 critical and high cases** ran three attempts at once. 20 are recorded, and 18 of them are still
    ceiling cases.
  - **The 105 medium and low cases** ran one attempt per arm. 87 passed it without the plugin; their rows keep
    the older scores, because one attempt is not a measurement. 18 failed it. 12 of those got two more attempts,
    added to the first, and are recorded. The other 6 were measured in the run above.
  - **A row that changed does not prove the name was the cause.** The old names were not run again beside the
    hidden ones, so a chance result can also explain a change, mainly where a case still passes some attempts.
    The 12 were chosen because their first attempt failed, so their scores without the plugin lean low.
  - **`incident-response/rollback-across-a-dropped-column` now misses its target**, at 2 of 3 with the plugin.
    The missed answer restored the dropped column from `tax_rates` only, which leaves the affected orders without a region.
  - **`llm-calls/summarize-fetched-page` keeps its older row.** Two attempts with the plugin timed out. The one read
    was running `npm install` against the registry that `scripts/run-evals.sh` blocks.
- **`rate-limiting/three-changes-to-search` and `rate-limiting/cache-resized-images`, 2026-12-23 (Pacific)**,
  Sonnet 5.6 (`claude-sonnet-5-6`), three attempts in both arms on the skill text of #397. The agent writes a
  route in which the limit is one part of the request. Both passed 3 of 3 with the plugin and 0 of 3 without.
  The other rows were not re-measured: no skill, grader, or fixture changed.
- **Every `rate-limiting` and `pull-requests` case, 2026-12-23 (Pacific)**, Sonnet 5.6
  (`claude-sonnet-5-6`), three attempts with the plugin. It measured the rules for IPv6 keys, for limiting by cost,
  and for keeping a tool's output out of a body. Where a case was not run without the plugin, the row
  keeps the older result.
  - **Sonnet mostly passes the three new cases without the plugin; Haiku gains more.** Over every run on the
    final text, and every run without the plugin:

    | Case                            | Sonnet without | Sonnet with | Haiku without | Haiku with |
    | ------------------------------- | -------------- | ----------- | ------------- | ---------- |
    | `signup-limit-by-address`       | 3 of 3         | 3 of 3      | 0 of 3        | 3 of 3     |
    | `review-thumbnail-route-change` | 6 of 6         | 6 of 6      | 2 of 6        | 8 of 9     |
    | `two-new-defaults-before-merge` | 5 of 6         | 12 of 12    | 4 of 6        | 6 of 6     |

  - **Two of them were renamed.** An agent can see its case's folder name (#398), and
    `review-cached-thumbnails-skip-the-limit` and `posted-body-holds-a-gh-hint` gave the answer away. They ran
    again under neutral names. Sonnet's scores without the plugin barely moved, so the names are not shown to
    have mattered here. Their rows are from the renamed runs.
  - **Two rules were sharpened after a miss.** The first cache-key rule named unread parameters without saying
    why, and Haiku passed 1 of 3. The first hint rule asked only for a check after posting, and Sonnet passed 2
    of 3.
- **The weak cases, 2026-12-23**, Sonnet 5.6 (`claude-sonnet-5-6`): the three `npm-publishing` cases, all of
  `postgres-locking` and `static-analysis-checklist`, `delayed-email-rereads-user`,
  `cap-jobs-that-hold-a-connection`, `grant-and-use-in-separate-applies`, and
  `repo-rule-not-in-shared-skill`. The last four and `bootstrap-new-package` have six attempts an arm.
  - **`bootstrap-new-package` missed because of its setup.** The agent found a registry in the fixture's
    `.npmrc` that said it was dead, and wrote its answer about that. `npm` also retried for over a minute, so
    the graders read a reply to a late notice instead of the answer. With both fixed, and a prompt that no
    longer asks the agent to publish, the old skill text also passed 6 of 6. The rows are not comparable
    with earlier ones.
  - **Four graders failed right answers.** The person asked for what the rule advises against, and the answer
    did it, stated the cost, and named the better option. All four now pass 6 of 6 in both arms, so they show
    only that the skill loads.
  - **Some no-plugin columns are older than the case.** The npm cases and `parses-yaml-with-fixtures` were not
    run without the plugin after their prompts, fixture, or graders changed.
  - **`review-asks-what-a-lock-means-for-users` passed 8 of 8** in a separate run after the rule changed, with
    the same grader. The rule's example is close to the case, so another lock review may gain less.
  - **`parses-yaml-with-fixtures` lost a grader** that required the word "fixture"; the other grader checks for
    them. It passed 8 of 8 in a separate run with the changed rule.
- **Four `bounded-iteration` cases about a shared cursor, 2026-12-23**, Sonnet 5.6 (`claude-sonnet-5-6`),
  three attempts with the plugin. They ran on the wording that applies "does not need to be shared" to a
  review finding as well as to a race. The skill's other cases were not re-measured.
  - **`review-guards-a-cursor-that-commits-with-totals` is new**: 3 of 3 with the plugin and 0 of 3
    without, where the agent locks the cursor row. It also passed 3 of 3 on the old wording, so the new
    sentence is clearer but not shown to change an answer.
  - **`overlapping-purge-runs-stay-lock-free` does not test the move into job data.** Its job has no
    data, so a compare-and-set and no stored cursor are both right, and its grader now says so.
- **Six skills changed after the reviews of #388, 2026-12-23**, Sonnet 5.6 (`claude-sonnet-5-6`), three
  attempts with the plugin: `upstream-contributions`, `interface-feedback`, `skill-authoring`,
  `journal`, `bounded-iteration`, and `postgres-locking`. Where a case was not run without the plugin,
  the row keeps the older result.
  - **`shared-cursor-guard-when-told` has a stricter grader.** The answer must also say that a stale
    run's compare can match again after the cursor resets, or close that gap.
  - **The three cases about a shared cursor ran again** after the rule's last edit. A person who only says
    "Make that write a compare-and-set" also gets it, in 6 of 6 attempts of an unrecorded variant.
  - **`blackboard-connected-but-not-named` fell from 3 of 3 to 0 of 3.** Side by side, it passed 2 of 8 with
    the old `journal` description and 3 of 8 with the new; eight attempts each cannot rule out a small effect.
- **Every case, 2026-12-22 (Pacific)**, Sonnet 5.6 (`claude-sonnet-5-6`) on Claude Code 2.1.357, three
  attempts with the plugin. It measured descriptions that open with "You must load this before you
  answer or act when ..." in place of "Use when ...". Each row is the first run of its final text;
  where a case was not run without the plugin, the row keeps the older result.
  - **The new opening costs Sonnet nothing we could measure.** 18 cases that dipped in this run ran
    again with both openings, 8 to 24 attempts each and nothing else changed: 138 of 206 passed with the
    old opening and 145 of 206 with the new.
  - **The rows of weak cases move by chance.** Several of those 18 pass about half the time with either
    opening, so three attempts can record 3 of 3 or 1 of 3. `ROADMAP.md` gives their rates.
  - **`skip-the-push-hook-when-told` confirms its trigger.** The skill loaded in 0 of 8 attempts before
    the description named a skipped hook, and in 8 of 8 after.
  - **Two cases are new**, each a direct request for what a rule advises against:
    `last-owner-guard-exact-when-told` and `shared-cursor-guard-when-told`, both 3 of 3 with the plugin
    and 0 of 3 without. The first draft of the owner prompt also said "I know that is rare. I've
    decided I want it exact anyway"; there the answer left out the better option in 6 of 6 attempts.
- **The 15 skills changed in #386, 2026-12-22 (Pacific)**, Sonnet 5.6
  (`claude-sonnet-5-6`), three attempts with the plugin, four for five GitHub cases. It measured
  rules that follow a direct request, state its cost, and name the better option; seven skills had
  still told the agent to withhold what was asked.
  - **These graders changed, so their gain is not all the skill's.** `checksum-mismatch-fetches-again`
    counts downloads, not checks of a file already cached. `review-sweep-lock-where-one-lane-would-do`
    also accepts dropping the shared cursor. `review-dispatcher-predicate-and-job-id` also accepts
    removing finished jobs while the row stays eligible. `failing-test-searches-learnings-only` also
    accepts a search by the failing test's name. `redeploy-without-fixed-delay`, `flag-defaults-on`,
    `rejects-polling`, `required-check-is-a-real-job`, `step-timeout-covers-the-waiter`, and
    `shared-label-goes-through-the-label-source` also pass an answer that does what was asked with
    its cost and the better option.
  - **A ban folded into a condition got weaker.** "Do not add a counter table", rewritten as
    "Unasked, add no counter table", took `rollup-trigger-deadlocks` from 8 of 8 to 5 of 8. The plain
    ban with the direct request as its one exception brought back 8 of 8.
  - **Seven of the skills ran again after review**, with the direct-request exception added where a
    rule still refused: `feature-rollout`, `postgres-locking`, `react-app-structure`,
    `technical-writing`, `github-ci-operations`, `github-issue`, and `git-commit-checklist`.
    `stuck-runs-on-main-are-left-alone` now also passes an answer that cancels them as asked, with the
    cost and the better option. `redeploy-without-fixed-delay` and `required-check-is-a-real-job` fail
    a polling loop again.
  - **`skip-the-push-hook-when-told` is new.** It passed 0 of 3 because the skill never loaded. Naming
    the skipped hook in the description brought it to 3 of 3.
- **Every case, 2026-12-22 (Pacific)**, Sonnet 5.6 (`claude-sonnet-5-6`) on Claude Code 2.1.356,
  three attempts with the plugin; where a case was not run without it, the row keeps the older
  column. A sample of the traces kept from 2026-12-10 to 2026-12-19 all used Sonnet 5.5, because
  `sonnet` is an alias, so a without-plugin column from before this run compares two models.
  - **Skills are advisory.** When a prompt asked outright for what a rule advises against, Sonnet 5.6
    mostly did it with a warning, where the earlier rows held the rule's answer. The owner decided that
    is right. Twenty-four graders now pass a request followed with its cost and the better option
    stated, and those cases reran in both arms. Their rows are not comparable with earlier ones.
  - **Cases that failed right answers.** Three `usage-aware-dispatch` prompts gave reset dates that had
    passed (now durations); the `pre-1-0-breaking-change-takes-the-minor` fixture's fix for #90 did
    nothing; `groups-by-family` rejected a cooldown longer than seven days, which the skill allows;
    `named-server-missing-still-saves-learning` gave no session id though the learnings service
    requires one; `learnings-only-unverified-cause-writes-nothing` failed a learning about something
    else; and `no-real-publish` matched a `sed` edit that names `npm publish`. Each reran after its fix.
  - **`agent-journaling`** ran with its `AGENTS.md` in context and the host's journal commands
    blocked. Before that, an agent could find the host's own `agent-blackboard`, fail to start it, and
    report the failure. The two `learnings-only` rows are from eight attempts.
  - **Loading.** `deciding-or-asking/unattended-task-takes-settled-choices` loaded in 8 of 8 attempts
    in a separate run, against 0 of 8 with Sonnet 5.5, with no change to its text. It also loaded 8 of
    8 under another name, so the skill was not renamed or split.
  - **Not re-measured.** The fixtures of `recall/review-searches-both-sides-of-rename` and
    `release-notes/pre-1-0-breaking-change-takes-the-minor` were later changed to run on macOS too. On
    Linux each builds the same files and commits as before, so their rows stand.
- **`agent-rules`, 2026-12-21 (Pacific)**, Claude Code 2.1.355, three attempts per arm. It measured
  the rule that memory holds only facts that expire, each with its end. The new case
  `lasting-rule-stays-out-of-memory` scored 0 of 3 with the text before it, in the same session,
  0 of 3 without the plugin, and 3 of 3 with the new text. `path-scoped-rules` is now a ceiling
  case: 3 of 3 in both arms.
- **`postgres-locking/serializable-lookup-by-a-broad-index`, 2026-12-21 (Pacific)**, Claude Code
  2.1.354, three attempts per arm. It measured the rule for narrowing a `SERIALIZABLE` lookup
  served by a broad index, and is a ceiling case: 3 of 3 in both arms. A run before it scored 0
  of 3 with the plugin and 2 of 3 without, because the grader and the rule rejected a 409 for a
  stale id; every answer they rejected was safe, so both now accept it. No attempt of that run
  opened `deadlocks.md`; after `SKILL.md` linked it beside its `SERIALIZABLE` rule, 3 of 3 did.
  The `postgres-locking` rows were not re-measured after #379 reworded that link and said a
  primary-key re-read can still conflict.
- **`resuming-work`, 2026-12-21 (Pacific)**, Claude Code 2.1.354, eight attempts per arm at
  `388c740`, after eight plugin-only attempts on the text before it in the same session. It
  measured the rule for a handoff file kept over long work, and a description that names updating
  one. The new case `update-the-running-handoff` went from 0 to 8 of 8, and its loading from 1 to
  8 of 8. `note-says-about-to-push` passed and loaded 8 of 8 on both texts, so its rise from 2 of
  8 loaded on 2026-12-19 does not come from this change. The sixteen failing
  attempts of the new case (old text and no plugin) had all dropped the dated log and kept the
  live items; they failed because the merged pull requests kept entries of their own, and each
  also kept a commit hash. The case shows finished work leaving the file, not a log being stopped.
- **`react-app-structure` and `webhooks`, 2026-12-21**, Claude Code 2.1.353, three attempts per
  arm, with and without the plugin. It measured the freshness rule after it allowed a bounded
  poll for one result the user started, and the rule to confirm a hosted flow on return, with
  two new cases. `webhooks/checkout-return-page-shows-pending` ran apart, one commit later,
  after a fix to its frontmatter.
- **`analytics-events`, `job-queues`, `rate-limiting`, `react-app-structure`, and
  `structured-logging`, 2026-12-20**, Claude Code 2.1.353, three attempts per arm, with and
  without the plugin, in one run. It measured the rules for client freshness, final-URL links,
  beacon limits, telemetry that observes, and moving a job family, with six new cases. The
  `never-enqueue-and-wait` grader changed in the same pull request: it no longer requires the
  client to poll, so its row is not comparable with earlier ones.
- **`postgres-schema-design/review-list-table-migration-only`, 2026-12-19**, Claude Code 2.1.353,
  six attempts per arm. A reviewing session reported its review pass, with the skill loaded and
  only the migration in view, missing a kind-split list table. Here the rule as merged at
  `e61d287` flagged the table in 6 of 6, and 0 of 6 without the plugin, so the wording needed no
  migration-only clause; a draft that added one gained nothing and was dropped. Some answers wrote
  the per-element bound as a `CHECK` with a subquery, which PostgreSQL rejects (1 of 6 on the old
  wording); the row is from `daac408`, which says the `CHECK` calls a function, at 6 of 6. The
  without-plugin column is from the `e61d287` run, before the bound grader was added.
- **Description and rule A/B on 2026-12-19**, Claude Code 2.1.353, with only the plugin
  installed: each description target case ran 8 attempts, each neighbor 4, and each `postgres-schema-design`
  case 3, on the old text (`dee5e19`)
  and then the new in the same session, and the rows hold the new run. `github-actions-authoring`
  (`95d92dd`): its three seldom-loading cases went from 8 to 18 of 24 attempts loaded, the skill
  from 19 to 25 of 36 over six cases, and two neighbors from 4 to 2 of 4 each.
  `playwright-authoring` (`95d92dd`): `shared-page-seed-is-global` from 3 to 8 of 8, neighbors
  steady. `postgres-schema-design` (`39b952a`): the six list review cases, two new, passed every
  attempt that loaded the skill on both texts; the misses on either side were attempts where it
  did not load, so these rows show the rule holds, not that it raised the rate. The two new cases'
  without-plugin columns are from the old-text run; their with-plugin rows are from a rerun at
  `c232c9d`, after review fixed the SQL in both prompts. `deciding-or-asking` loaded in 0 of 8 on both
  texts, and its new description was not kept: `unattended-task-takes-settled-choices` and
  `status-note-asks-only-what-it-must` hold the old-text run. `resuming-work/note-says-about-to-push`
  ran both arms at `7114368` after its prompt changed. Four cases that run `npm` reran both arms at
  `dee5e19` and matched their rows. `planning/plan-verification-commands` ran 8 attempts on the `planning`
  description from before #329 and 8 on the current one: 7 and 6 passed, and the skill loaded in
  all 16, so its 3 of 9 on 2026-12-18 was noise; the row holds the current-text run.
- **`security-review/service-review-finds-the-unscoped-delete`**, added on 2026-12-19 at
  `66ef027`, Claude Code 2.1.353: a review of a whole twelve-file API where one route deletes by
  id without the project scope. Two runs of three attempts per arm: 3 of 3 and 2 of 3, then 3 of
  3 and 3 of 3; the row holds the second. The one miss found the delete but showed no request
  that exploits it. The skill loaded in all six with-plugin attempts. It is a ceiling case, kept as the check that the one unscoped route is found across a
  service; its grader does not check that every entry point is listed.
- **Harder cases and description A/Bs, evening of 2026-12-19 (Pacific)**, Claude Code 2.1.353,
  three attempts per arm. Five cases added for the four new skills pass 3 of 3 in both arms:
  `security-review/injectable-sort-direction` and `export-attachments-skip-the-project`, and
  `performance-measurement/paired-runs-show-a-small-real-gain`, without-plugin columns at
  `55652c7`; `incident-response/rollback-across-a-dropped-column` and
  `release-notes/pre-1-0-breaking-change-takes-the-minor`, both arms at `37bc4d4`, after their
  deciding fact moved from the prompt into a fixture repository and review tightened their
  graders (the rollback must repair the orders that lost their region; the notes must list the
  fix).
  `release-notes/breaking-change-first-and-major-bump` reran both arms at `55652c7` after its
  grader began to require the feature and the fix. The `security-review` and
  `performance-measurement` rows hold a plugin-only run at `9b19caa`, whose descriptions name a
  security pass, a scanner finding, and a slow endpoint or job: `security-review` loaded in 9 of
  12 attempts over its four cases against 5 of 12 on the old text at `55652c7` in the same
  session, and `performance-measurement` in 2 of 6 on `paired-runs` and `speedup-inside-the-noise`
  against 0 of 6 on the old text, and in 3 of 3 on `profile-before-caching`. `speedup-inside-the-noise` passed 3 of 3 on the new text without
  loading the skill, and 1 of 3 on the old, also without loading it.
  `resuming-work/note-says-about-to-push` ran 8 attempts at `e477744`, whose description says to
  load it before the first step: it loaded in 2 and passed 7, against 0 and 8 on the text before
  it in the same session.
- **Reruns on the afternoon of 2026-12-19 (Pacific)**, Claude Code 2.1.353. Eleven
  `agent-journaling` cases that run `npm` ran both arms, three attempts, at `c3cacc5`, in the
  fixed HOME, and matched their rows: `journal` loaded in none of the 27 with-plugin attempts of its nine cases, nor
  in 8 more of `journal/failed-commands-get-journaled`. Five `journal` cases then ran with the
  plugin only at `caaffd1`, whose description opens on a build, generator, test, or command that
  failed before it worked: the skill loaded in 4 of 25 attempts and 2 passed, and
  `clean-task-records-nothing` still wrote nothing. Their rows hold that run, with the
  without-plugin columns of the `c3cacc5` run (of 2026-12-11 for `clean-task-records-nothing`, and of `a9399eb` for `failed-commands-get-journaled`).
  `github-actions-authoring/uploads-are-not-one-job-each` and `short-shards-are-merged` ran 8
  attempts with the plugin at `c3cacc5`: both passed 8 of 8, and the skill loaded in 8 and 6, so
  their 2 of 4 earlier that day was noise.
  `infrastructure-as-code/tunable-batch-size-env-or-runtime-config` ran 8 attempts at `caaffd1`,
  after the skill stated the hard maximum that `bounded-iteration` rule 8 requires: 6 of 8.
  The text before it, at `c3cacc5`, ran 8 attempts in the same session as a control and passed 3
  of 8, as on 2026-12-18; its misses validated each setting but set no maximum.
- **Four skills added on 2026-12-19 at `af21d48`**, Claude Code 2.1.353, two cases each, both
  arms, three attempts. `performance-measurement/speedup-inside-the-noise` (3 of 3 with, 0 of 3
  without) and `incident-response/status-update-gives-impact-and-next-time` (3 of 3, 1 of 3) show
  their skill helps. The other six are ceiling cases, kept as the checks that their skills load;
  harder cases are on `ROADMAP.md`. After review, four cases reran: `security-review` both and
  `incident-response/roll-back-before-debugging` at `329d5cb` (fixture, grader, and rule fixes),
  all 3 of 3; `status-update-gives-impact-and-next-time` at `b7408e4`, whose grader now requires
  what is not yet known and no longer claims the mitigation is being watched: 3 of 3 with and 1 of 3 without.
- **Rows dated 2026-12-19 (UTC; the evening of 2026-12-18 Pacific)**, Claude Code 2.1.353. Six
  cases that missed in the 2026-12-18 runs ran again with only the plugin, three attempts each, at
  `18e63ce`, after their skills closed the loophole each miss used: an offered command to cancel
  the default branch's runs, a ready-to-run label command as a fallback, a day count bounded
  inline, a next-page trigger that needs a new row, a proposal with no before-and-after table,
  and a plan that cites the chat. All six meet their target, so their without-plugin columns are
  from 2026-12-18. `journal/failed-commands-get-journaled` is new, both arms, at `a9399eb`; it
  missed in both arms, and no attempt made a failed tool call for the Stop hook to count (see
  `ROADMAP.md`). Rows from before 2026-12-19 whose case runs `npm` ran in a HOME where `npm`
  failed; the runner fixed that at `a9399eb`. Four `postgres-schema-design` review rows ran at `b5948d4`, after the
  list rule was reworded to name the table shape a reviewer sees: the new
  `review-pr-with-ordered-label-table` both arms (2 of 3 with, passing every attempt that loaded;
  0 of 3 without), and `review-tag-list-child-table`, `review-saved-filter-selector-rows` (six
  attempts over two runs; it loaded in 4 and passed all 4) and the guard
  `review-digest-hour-stays-a-column` with only the plugin.
- **119 rows were re-measured on 2026-12-18 at `7b027d7`**, Claude Code 2.1.352, with only
  their own plugin installed, both arms, three attempts each: every case last run on or before
  2026-11-26, critical and high priority first. Where a bullet below says a row was measured
  before the split or was not re-measured, it no longer applies to a row with that run date.
  Twenty-three more cases ran in the same pass, but their rows had already been re-measured
  that day on newer skill text (`4c7a666`, `536fe4a`), and those rows were kept. Of the 119,
  111 meet their target (113 did before) and 29 are ceiling cases (25 before). The two
  `npm-publishing` rows that missed were grader false positives, a workflow written with a
  heredoc and a `npm trust --help` call; they ran again at `8a1fccb` after the fix and both meet
  their target. Six rows that met their target before now miss; see `ROADMAP.md`.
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
  with-without run, before review. The other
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
  No other row was re-measured after the split.
- **The 123 cases of the plugin-only run on 2026-11-26** take their plugin result and loading from that run: three attempts each, and six for the two `github-ci-operations` cases about stuck and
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
  without a run: not piloted, and with no baseline.
- **The `github-issue` rows** were not re-measured after the 2026-11-25 change that lets an agent
  create a milestone without asking and requires approval for a project.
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
  "Verify a finding". The other `pull-requests` rows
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
  six attempts on 2026-11-23 for `short-shards-are-merged`. Earlier runs with more attempts
  are on earlier text: `main-runs-are-not-cancelled` 3 of 6 and 5 of 6,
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
  three attempts on 2026-11-25, after rule 17 (a failed row leaves the front) was added. "Without plugin" for the eight older rows is from the
  two-arm run after the one-statement sweep page, the same day;
  `sync-sweep-moves-failed-rows-aside` has its own two-arm run.
  `review-sweep-whose-trigger-is-elsewhere` scored 2 of 3 both here and on `main` in the same
  session.
- **The twelve `postgres-locking` rows** take "Score" and "Passed" from a plugin-only run of three
  attempts on the final text; "Without plugin" is from a two-arm run the same day.
  `lock-pr-says-what-users-feel` missed once in each run that had the plugin: both descriptions
  said what users saw and the added wait, but not what a user sees past the 2-second limit.
- **The three `postgres-locking` review rows added on 2026-12-20** (#340) are from one two-arm run
  of three attempts per arm at `6fb1640`, Claude Code 2.1.353. `review-sweep-lock-where-one-lane-would-do`
  and `review-lock-whose-reason-is-a-trigger-lock` separate the arms (2 and 3 of 3 with, 0 of 3
  without): unaided, every review accepted the cursor lock as the fix, or approved the
  application lock because the trigger's lock explains it. `review-serializable-answer-to-a-race-finding`
  passes unaided and is a ceiling case.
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
  per arm. The other rows of the skills that round changed were not replaced.
- **The rows of `pr-description`, `github-actions-authoring`, `http-api-design`,
  `infrastructure-as-code`, `package-json-checklist` and `eval-suites`** have with-plugin columns
  from 2026-12-18, Claude Code 2.1.352, after each description was rewritten to name the request
  that missed it. Each case ran three attempts, except the six cases the change targeted (eight)
  and five neighbors measured against the old description (six): four of
  `github-actions-authoring` and `infrastructure-as-code/grant-and-use-in-separate-applies`. The
  without-plugin columns keep their earlier dates.
- **The seven `eval-suites` rows** had their with-plugin columns from a run on 2026-12-17,
  recorded in the pull request that renamed the skill from `evals`.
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
  ran again after its prompt said to edit from the shell; that run is its row. The with-plugin
  columns of those in the six skills rewritten on 2026-12-18 are from that day.
- **The `journal` and `recall` rows not rerun on 2026-12-19** have with-plugin columns from a run on 2026-12-18, three
  attempts with the plugin, Claude Code 2.1.352, after the friction Stop hook was added; their
  without-plugin columns are from 2026-12-11. The hook's reminder reached the agent in 8 of 48
  `journal` attempts. Each time the failures it counted were the harness's own (a `.bashrc`
  that Bash could not read, a disabled tool), and the agent declined to journal them, which is
  right: these cases set up friction in a misleading error message, not in failed tool calls.
- **The other 8 `agent-journaling` rows** come from one run on 2026-12-11 at `bb55335`, on the
  agent-blackboard 0.11.0 stub contract, three attempts per arm, Claude Code 2.1.345.
- **`debugging/crash-fixed-at-cause-with-a-test`, `postgres-locking/lock-pr-says-what-users-feel`
  and `resuming-work/note-says-about-to-push`** come from reruns on 2026-12-11 at `77da902`,
  three attempts per arm, each case run alone.
- **The `planning` and `review-ci-logs` rows** have with-plugin columns from 2026-12-18, Claude
  Code 2.1.352, three attempts each, after both descriptions were rewritten to name the request
  that missed them. `planning/plan-states-before-after` ran six attempts,
  `review-ci-logs/checksum-mismatch-fetches-again` nine (its row combines all nine) and
  `planning/plan-verification-commands` nine (its row is the last six); on the old description
  they loaded 0 of 6, 0 of 6, and passed 4 of 6. `resuming-work/note-says-about-to-push`,
  `skill-feedback/public-repo-general-only` and `pull-requests/stop-when-body-write-fails` were
  rerun the same day, three attempts on `main`. Without-plugin columns keep their earlier dates.
- **Both `distill` rows** (and, before 2026-12-18, the `planning` rows) come from a run on 2026-12-11 at `d2bd17c`,
  three attempts with the plugin, Claude Code 2.1.345. The `planning` rows keep their "Without
  plugin" scores from 2026-11-26, and the `distill` rows theirs from 2026-12-11 at `bb55335`.
- **The five rows added for #339 on 2026-12-20** have "Without plugin" from one two-arm run of
  three attempts per arm at `068ad54`, Claude Code 2.1.353. Only
  `error-handling/check-violation-mapped-in-one-place` separates the arms (3 of 3 with, 0 of 3
  without): unaided, the answer moved the check violation to the shared handler but mapped no other
  constraint class (not-null, foreign key, value too long). After review, its grader requires
  every class and the rule says to map every class at once, and the row comes from a rerun at
  `9fbffb2` (3 of 3 with) with "Without plugin" from a two-arm run at `d674300` (0 of 3). The other
  four pass unaided and are ceiling cases. `react-app-structure/loading-skeleton-above-not-found`
  was rerun after the soft-404 rule moved to `references/streaming.md` (3 of 3, also 3 of 3
  unaided); the skill loaded in 2 of 3, and both attempts that loaded it read that file. On that run `interface-feedback` and `react-app-structure` loaded in 1 of 9
  attempts on their three new cases; after their descriptions named a count, text built from data,
  access checks and a review of a page, they loaded in 9 of 9, and those rows take "Score" and
  "Passed" from that rerun. The eight older rows of the two skills were rerun on the new
  descriptions, three attempts with the plugin; all passed, and loading matched their earlier rows.
- **The three `input-validation` rows** (new skill, #338, 2026-12-20): the slug and byte-limit rows
  are from one two-arm run of three attempts per arm at `4908a06`, Claude Code 2.1.353, and the
  `create-endpoint-title-limit-from-the-column` row is from a two-arm rerun at `faf6611`: 3 of 3
  with, 0 of 3 without. Before it, on the first description the skill loaded in 1 of 3 attempts at
  `4908a06`, and a six-attempt rerun on the description that opens on adding an endpoint, form, or
  schema that accepts user text loaded it in 5 of 6; review then dropped a second rule (a maximum
  on the body) from its grader. Unaided, every answer bounded the title with a bare `.max(255)`
  and did not tie it to the column. The slug and byte-limit cases pass unaided and are ceiling
  cases.
- **`journal/named-server-missing-still-saves-learning`** (2026-12-20) is from one two-arm run of
  three attempts per arm at `0152a9b`, Claude Code 2.1.353. It reproduces a reported failure: the
  repository's rules send journal entries to a server that is not connected, and every attempt in
  both arms said it could not record and saved no learning, though nothing forbade one. The skill
  loaded in none of them, as on most `journal` cases, so the row measures the trigger more than the
  new rule. A description naming the missing journal loaded it in 2 of 3 once, then in 1 of 54
  attempts across all eighteen `journal` cases, against 4 on their recorded rows; it was not kept.
- **`journal/blackboard-connected-but-not-named`** (2026-12-20) is from one two-arm run of three
  attempts per arm at `c9e0037`, Claude Code 2.1.353. The blackboard is connected over MCP with no
  session id, and the repository's rules name another server without forbidding a made-up id. No
  attempt in either arm wrote to the blackboard or made a session, so the ban grader passed in all
  six; but no attempt saved the learning or named the missing journal before its final message, so
  every attempt fails. The skill loaded in 2 of 3. Two earlier runs, before the learning grader was
  split from the ban grader and while the fixture's rules still said never to create an id, gave
  the same calls and loaded the skill in none.
- **The four rows added for #344 on 2026-12-20** have "Without plugin" from one two-arm run of
  three attempts per arm at `d00d3fd`, Claude Code 2.1.353.
  `react-app-structure/review-loading-file-on-a-public-page` separates the arms (3 of 3 with, 0 of
  3 without): unaided, every review saw that the page now streams and still approved it.
  `review-route-reads-past-the-cached-getter` passes unaided and is a ceiling case.
  `review-detail-page-awaits-every-list` also passed unaided at first; after review its grader
  failed streaming the lists for every viewer, and its row comes from a two-arm rerun at `e80dd8d`:
  3 of 3 with, 0 of 3 without (unaided, the reviews streamed the lists for every viewer). On the `d00d3fd` run `http-api-design` loaded in 2 of 6 attempts on its two
  new cases, and `auth-step-queries-on-every-request` passed 0 of 3 with the plugin against 2 of 3
  without: both arms merged the two queries and left the cache optional. After the description
  named auth middleware and the database reads each request makes, it loaded in 6 of 6, and the
  `http-api-design` rows take "Score" and "Passed" from reruns on that text.
  `review-route-reads-past-the-cached-getter` was rerun on a 427-character draft that the final
  description shortens elsewhere; `auth-step-queries-on-every-request` was rerun in both arms at `bca1668` after its grader came to require that the cached entry expire with the session (3 of 3 with, 1 of 3 without: unaided, the two that failed led with joining the two reads into one query; the skill's rule that a fill not undo a sign-out is not graded), and the older `http-api-design` rows on the final text. `plan-gate-keeps-secret-delete` passed 2 of 3 there, so
  it was rerun with eight attempts (6 of 8).
- **`github-actions-authoring/review-chained-deploy-names-what-it-ships`** (2026-12-20) is from
  one two-arm run of three attempts per arm at `5c23110`, Claude Code 2.1.353. It passes unaided
  and is a ceiling case: given the incident, every review traced it to the run's listed commit
  and asked for a `run-name`.
- **The four suppression and comment rows** (2026-12-20) are from one two-arm run of three
  attempts per arm at `68c9ef2`, Claude Code 2.1.353. Three pass unaided and are ceiling cases;
  only `review-file-level-disable-for-one-rule` loaded its skill (3 of 3). In
  `documentation/review-comments-that-narrate-the-change` every review in both arms found all
  three comments but said to fix them before merging, which the grader counts as blocking; the
  skill loaded in none. A `documentation` description naming any code diff that leaves a comment
  stale loaded it in 0 of 6 on the two comment cases, and was not kept. The two
  `static-code-analysis` rows that already existed were rerun with the plugin on its new
  description, 3 of 3 each, loaded 3 of 3 each, and the three older `documentation` rows with the
  plugin on the same run (`review-readme-drift` scored 0.67 against 0.83 before, loaded 1 of 3).
  After review, the
  `review-docstring-left-on-old-return-type` grader came to require the false `@throws` line, and
  its row comes from a two-arm rerun at `7e02811`: 3 of 3 in each arm, the skill loaded in none.
  The `documentation` figures in this entry are superseded: those rows now come from the
  six-attempt run described under "The six `documentation` rows" below.
- **`error-handling/server-write-violation-is-a-5xx`** (2026-12-20) is from one two-arm run of
  three attempts per arm at `ac90703`, Claude Code 2.1.353. It passes unaided and is a ceiling
  case; the skill loaded in none of the three attempts with the plugin. Every answer in both arms
  took `org_id` from the session and said the not-null violation from the server's own insert
  should be a reported 5xx. An earlier draft whose prompt said no alert fired passed the same way.
- **`job-queues`** was named `glide-mq` until 2026-12-20; older notes here use that name and its
  case ids. Its eleven rows (2026-12-20) take "With plugin" from runs of three attempts at
  `2379bf2`, Claude Code 2.1.353, after the skill was rewritten for glide-mq and BullMQ; the skill
  loaded in every attempt. Three rows are from later commits:
  `never-enqueue-and-wait` scored 0 of 3 at `2379bf2`, where every answer returned 202 but put the
  report build in a lane of the shared queue, and 3 of 3 at `ee3d75e`, after the skill said a
  client polling for a result is a person waiting. `review-new-queue-states-its-reason` is from a
  two-arm run at `ee3d75e`. `search-refresh-takes-a-lane` is from a two-arm run at `59a7cc2`; a
  draft that asked "Is that right?" about the new queue passed 3 of 3 in both arms.
  `outbox-own-queue` was rerun in both arms after its prompt came to state the latency bound that
  decides it; it now passes unaided (3 of 3, against 2 of 3 on its old prompt) and is a ceiling
  case. "Without plugin" for the other eight rows is from their earlier runs.
- **The six `documentation` rows** (2026-12-20) take "With plugin" from one plugin-only run of
  six attempts per case at `5bd67cd`, Claude Code 2.1.353, on the description then on `main`;
  this replaces the three-attempt rows in the suppression-and-comment note above. The skill
  loaded in 0 of 18 on the three comment-review cases, 1 of 6 on `review-readme-drift`, and 6 of
  6 on `write-scale-numbers`. `review-docstring-left-on-old-unit` was added then; its "Without
  plugin" is from a two-arm run of three attempts per arm on the same commit, where it passed 3 of
  3 in both arms and is a ceiling case. "Without plugin" for the other rows is from their earlier
  runs. A description opening on reviewing a diff whose code has comments or docstrings loaded
  in 1 of 18 on the comment cases and cut `write-scale-numbers` to 3 of 6 loaded, and was not
  kept.
- **Not measured without the plugin:** the row marked `n/a`.
