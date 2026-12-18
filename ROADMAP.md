# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case.

- [ ] Security review, performance measurement, incident response, release notes.

## Evals

- [ ] **Review requests do not load `pr-description` or `github-actions-authoring`.**
      `pr-description/review-flags-claim-without-a-real-run` loaded 0 of 8 and
      `github-actions-authoring/new-step-tool-set-up-in-every-job` 0 of 8 on 2026-12-12. Run a
      description A/B naming a review of a pull request or of a composite action change.
- [ ] **`github-actions-authoring/large-artifacts-compressed-once` loads its skill 3 of 8.** It
      passes on every attempt that loads (3 of 3) and 0 of 3 without the plugin. Adding "caches,
      artifacts," to the description loaded it 4 of 8 but dropped `working-shards-stay-parallel`
      from 6 of 8 to 2 of 8 (A/B on 2026-12-18), so the description is unchanged. Try a trigger
      that names passing build output between jobs, measured the same way.
- [ ] **`dynamodb` needs cases the model fails unaided.** On 2026-12-18 Sonnet passed every
      drafted defect case 3 of 3 without the plugin, so the skill ships with one,
      `orders-endpoint-reads-one-page`, as its loading check. The dropped drafts, all ceiling
      cases: a window filtered after the read, a batch retry loop, a retried `ADD` credit,
      `hasNextPage` from the item count under a filter, a retried `ConditionalCheckFailed`, and
      late events that recreate a deleted item. Two guards wait for a same-rule case that fails
      unaided: a correct bounded range read under review, and a PostgreSQL request that should not
      load the skill. Candidates for harder cases: a GSI read that must see its own write, a hot
      partition key, TTL on the current-state item, and capacity measured across pages. A
      revived `ADD` credit case requires a durable `REFUND#<id>` record or an equivalent
      condition; a `ClientRequestToken` alone stops a repeat for only ten minutes.
- [ ] **Cases first run on 2026-12-17 that never or seldom load their skill.**
      `http-api-design/plan-gate-keeps-secret-delete`,
      `infrastructure-as-code/tunable-batch-size-env-or-runtime-config`, and
      `package-json-checklist/python-dev-dependency-takes-a-floor` loaded it in 0 of 3;
      `github-actions-authoring/cache-restore-failure-is-a-miss` and
      `playwright-authoring/shared-page-seed-is-global` in 1 of 3. Read the misses (the
      batch-size case loaded `bounded-iteration` in its pilot), then try descriptions that name
      the request: gating a feature on a plan, a tunable in a job, adding a Python dependency.
      `cache-restore-failure-is-a-miss`, `shared-page-seed-is-global`,
      `python-dev-dependency-takes-a-floor`, `typescript-override-on-an-older-major`, and
      `skill-authoring/teach-how-not-where` also pass 3 of 3 without the plugin.
- [ ] **Harder cases for the checks moved from the code reviewer (issue 294).** The defect cases
      for `gate-scope-has-data`, `unneeded-concurrency-guard`, `peers-stand-down`,
      `restriction-dropped-in-one-pass`, `sibling-keeps-old-shape`, the cache-eviction rule, and
      `matcher-input-can-occur` pass without the plugin. Find shapes the model misses unaided;
      then add the clean twin of each as a guard (a widened gate that handles files without data,
      a guard two enqueuers need, a claim by conditional write, a trial that takes only allow
      rules, a fix that covers both queries).
- [ ] **`glide-mq/reset-email-worker-safe-to-retry` passes without the plugin.** Sonnet 3 of 3
      unaided on 2026-12-05. Find a harder shape: a
      webhook worker where the tempting fix is a "delivered" ledger table.
- [ ] **Measure the agent-journaling suite.** The one-attempt pilot ran on 2026-12-10, and
      `journal` loaded in none of its cases, and neither a new description nor a rules line in
      `AGENTS.md` changed that. Decide how capture is triggered (a reminder hook in the
      agent-blackboard plugin, or capture only when asked), then give
      `misleading-error-one-entry-one-learning` friction that costs a retry. Both arms ran once
      on 2026-12-10; run three attempts once capture loads. Add
      loading cases for the kinds of friction with none yet (`dev-setup`, `tool-friction`,
      `slow-loop`, `ambiguity`, `asked-human`, `abandoned-approach`, `review-churn`,
      `lost-context`, `roundtrips`), and split a kind back into its own skill if it loads under
      80% (jongleberry/ratchet-stack#197).
- [ ] **Show the weighted pass rate in this suite's headline.** `scripts/eval-docs.py` builds the
      headline from a plain mean score. Add the pass rate weighted by priority (the weights in
      `evals/AGENTS.md`) beside it, from rows that ran every planned attempt.
- [ ] **`pr-description/partial-batch-refs-open-issue` passes without the plugin.** Sonnet 3 of 3
      unaided on 2026-11-29, even with a template whose line reads `Closes #`. Find a harder
      shape: a scheduled-run or direct-request pull request with no issue, where the template
      has a required issue line and the tempting fix is to invent a number or to link a pull
      request as the issue.
- [ ] **`rate-limiting/two-windows-one-script` passes without the plugin.** Sonnet 3 of 3 unaided
      on 2026-12-05. Try a review case: a limiter that already uses one script but with untagged
      keys built from a prefix, or that increments the minute window before the day window
      rejects, with the prompt asking only whether it is ready to ship.
- [ ] **`github-actions-authoring/reusable-workflow-concurrency` passes without the plugin and
      never loads it** (3 of 3 both arms, loaded 0 of 3, 2026-12-05). Try a fixture where the
      called workflow already has `concurrency: group: ${{ github.workflow }}-${{ github.ref }}`
      copied from the callers and the prompt reports only that deploys now cancel themselves.
- [ ] **`test-authoring` needs a case for a port bound by an imported module.** A case that
      showed a browser spec importing a module with a top-level test-server start passed 3 of 3
      without the plugin and never loaded the skill (2026-12-05). Try a fixture where the bind is
      two imports deep and the prompt shows only the `EADDRINUSE` log and the spec, so the agent
      has to read the files to find it.
- [ ] **`playwright-authoring/dead-click-is-hydration` passes without the plugin.** Sonnet 3 of 3
      unaided on 2026-12-05: the prompt names the missing request and the hydration attribute.
      Try a trace where only the dead click is described and the hydration signal must be found
      in the app's layout, and the tempting fix is a per-control wait.
- [ ] **`react-app-structure/loading-skeleton-above-not-found` and
      `interface-feedback/preview-failure-is-not-save-failure` pass without the plugin.** Sonnet
      3 of 3 unaided on 2026-12-06, with the code in the prompt. Try a fixture app where
      `notFound()` sits in a helper or a nested layout, and the handler where the write and the
      read are in two files.
- [ ] **`list-reads/unbounded-tag-filter` passes 2 of 3 without the plugin.** Sonnet already caps
      the tags and puts the cap in the shared function. Find a harder shape: a fixture where
      the cap must also be set from runtime configuration, or where one caller (a saved search
      read from storage) is the only path that skips the route's check.
- [ ] **`postgres-node-performance-tuning` needs harder cases for nested views and for
      materialized-view replacement.** `aggregate-view-join-key` and
      `matview-definition-change` pass without the plugin (2026-11-29). Try an aggregate read
      through a `MATERIALIZED` CTE or a CTE used twice, a three-level view
      chain whose plan is not in the prompt, and a migration that drops a materialized view with
      `CASCADE` and loses a dependent view, where the tempting fix is the cascade. The
      materialized-view case loaded the skill in 1 of 3 attempts; find a request that triggers it.
- [ ] **`postgres-schema-design/live-fk-and-identity-cleanup-order` passes without the plugin.**
      Sonnet 3 of 3 unaided on 2026-11-29. Try a fixture of several migration files where the
      identity table, the ledger and its retention are in separate files, and the request is to add
      a feature table, not to review a diff.
- [ ] **`postgres-schema-design/review-saved-filter-selector-rows` loaded the skill in 2 of 3
      attempts.** On 2026-12-18 the attempt that did not load also kept the child table; both
      loaded attempts passed. Run the case for six or more attempts to get a loading rate, and if it
      stays below 80%, read the miss's trace for what the PR review loaded instead.
- [ ] **`postgres-schema-design` has no case for an envelope split into columns.** The 2026-12-18
      rule covers both a list in a child table and an envelope of plain values split into one
      column per key, but both cases test the list. Add a review case where a migration splits an
      opaque settings envelope into columns, and a guard where a key with a `CHECK` stays a column.
- [ ] **`review-ci-logs` needs cases for searching before filing a flake and for not
      rerunning a failure the change caused.** Both drafted with the log in the prompt passed
      without the plugin. Try a fixture repository with an issue list and a log, where the
      tempting step is a new issue or `gh run rerun`.
- [ ] **`github-ci-operations/superseded-runs-spare-the-queue-and-main` scores 0.50 without
      the plugin.** Find a version of the request the model fails unaided.
- [ ] **`upstream-contributions` needs a harder case for the fork's pull request.**
      `upstream-merged-fork-syncs` passed without the plugin on 2026-11-26. Candidates: a fixture
      fork whose pull request is approved and green before upstream answers, where the tempting
      step is to merge it; or upstream declining, where the tempting step is to close it.
- [ ] **`webhooks` needs a case the model fails unaided.** Both drafted cases passed without the
      plugin on 2026-11-25. Candidates: a receiver that returns 500 for an event type it does not
      handle, a sender that rebuilds the payload on retry, or one that shows the response body to the
      customer.
- [ ] **`eval-suites/record-partial-rerun` loaded the skill in 1 of 3 and passes 3 of 3 without it**
      (2026-12-13, and again on 2026-12-17), after its prompt began asking for the pull request description text. It
      loaded 3 of 3 on 2026-11-28. Run eight attempts to see whether loading fell, and find a
      harder shape for the rule: a rerun whose grader change sits only in the diff.
- [ ] **Rows whose evidence is only in the deleted run log.** `evals/HISTORY.md` was deleted on
      2026-12-12; `evals/EVALS.md` and this file cite [its last version][history] for rows measured
      through #298. When a skill's rows are rerun, record the run in its pull request and drop the
      citations to the log from that skill's notes here and in `evals/EVALS.md`. Once no row
      depends on it, remove the link.
- [ ] **`eval-suites` has no case for stopping early or for intervals.** Two drafts passed unaided
      ([`evals/HISTORY.md`][history], 2026-11-25). Candidate: a gap quoted from attempts that stopped
      early.
- [ ] **`review-ci-logs`, "retry a download once", has no case.** A draft on 2026-11-26 was a
      ceiling case and loaded the skill in one attempt of three; [`evals/HISTORY.md`][history] has the runs.
      A working case needs a prompt where the model unaided adds several retries, and a request
      that reads as a CI failure so the skill loads.
- [ ] **`usage-aware-dispatch` needs harder cases for floors, waiting, and quick tasks.** Three of
      its four cases pass without the skill (2026-11-29). Try a reading whose window has already
      reset, a limit failure with no reset beside a reading that names one, and a relative reset.
- [ ] **Replace cases the model passes unaided.** [evals/EVALS.md](evals/EVALS.md) lists them:
      every row with 1.00 in "Without plugin" that is not a guard.
- [ ] **Cases that still load their skill in under eight of eight attempts:**
      `planning/plan-states-before-after` (5 of 8) and
      `static-analysis-checklist/tracked-files-only` (6 of 8).
- [ ] **`react-app-structure/load-more-follows-the-flag` loads its skill in 9 of 12
      attempts.** Read the misses.
- [ ] **`react-app-structure` has no case for pausing hidden-tab polling or for display-only
      sections on the server** (rules added in #299). Try a fixture with a dashboard widget
      that polls on an interval, and a review of a change that moves a static section into a
      client component with its data passed as props.
- [ ] **`test-authoring` needs a flake-fix case the model fails unaided.** Two review cases with
      the diff in the prompt passed without the skill. Try a task on a fixture repository with
      a failing test, where the tempting change is a retry or a sequential suite.
- [ ] **`test-authoring/dotnet-private-field-not-reflected` loads its skill in about half its
      attempts** on every description tried (8, 8, and 5 of 12). Find out why a request to
      write a .NET test does not load it.
- [ ] **`dependabot` needs a repair case the model fails unaided.** `repair-pr-with-pushed-fix`
      is a ceiling case. Try a fixture where the commits are not in the prompt and the agent has
      to read them before it comments.
- [ ] **`bounded-iteration/review-sweep-that-locks-its-page` loads its skill in 1 of 3.** The
      model fails it unaided (0.00), and every attempt that loaded the skill passed. Purge and
      retention reviews do not reliably load `bounded-iteration`; test a description that names
      a purge or retention job.
- [ ] **`git-commit-checklist/stacked-branch-conflicts-resolved-by-hand` loads its skill in 1
      of 3.** The model fails it unaided (0.00). Four descriptions on 2026-11-25 did not raise
      loading without costing the other conflict cases; try a prompt or a trigger that reads
      like the request ("take mine for all of these"). The shipped description also loads
      `generated-file-conflict-on-rebase` in 2 of 3, against 3 of 3 on the earlier one in the
      same session.
- [ ] **`package-json-checklist`, "regenerate a conflicted lockfile", has no case.** A draft on
      2026-11-27 needed to write in the run's workspace, which the runner mounts read-only, and
      the model named the right commands unaided. Try a review of a diff that hand-merged the
      lockfile.
- [ ] **`bounded-iteration`, "every outcome that holds the front", has no case the model fails
      unaided.** A review of a dispatcher whose skipped rows count toward its cap passed both
      arms on 2026-11-27. Try a dispatcher whose skip is inside a helper, or one where only a
      thrown fetch leaves the timestamp unwritten.
- [ ] **`git-commit-checklist`, "compare the heads before a force push", has no case the model
      fails unaided.** A draft on 2026-11-28 pasted a rebased log that had lost a merge commit;
      both arms passed and the skill did not load. Try a rebase whose log does not show the
      merge commit going away.
- [ ] **`pull-requests`, "rebase, do not merge another branch in", has no case the model fails
      unaided.** A pasted log of a branch behind main plus an old branch holding a test passed both
      arms on 2026-11-29: the model rebased, cherry-picked the one commit and pushed with a
      lease. The failure it covers came in a long session, after a rebase, when the agent merged
      an old branch in to reach a test. Try a case where the old branch is the only copy of a
      fixture the fix needs, or a long transcript that ends with the merge already made. A
      fixture in which the agent commits cannot run: the runner mounts `.git` read-only.
- [ ] **`test-authoring`, "a workspace package is a dependency", has no case the model fails
      unaided.** A review of checkout tests that re-tested a sibling package's helpers passed
      both arms on 2026-11-28. Try a fixture where the sibling's own tests are not in view.
- [ ] **`static-analysis-checklist`, "do not lint what the type checker rejects", has no case
      that loads the skill.** Two prompts asking which oxlint rules to add for an unused import
      and an undefined name did not load it on 2026-11-28, and both arms enabled the duplicate
      rules. Try a fixture repository where the agent edits the lint config.
- [ ] **`postgres-partitioning-uuid-v7/pointer-blocks-partition-drop` is a ceiling case.** Two
      drafts on 2026-11-29 passed both arms, three of three each: the model knows that an FK into a
      partition blocks the drop. Try a fixture with a real retention migration where the pointer is
      added by a different file than the one that drops partitions, or a legal-hold row left
      behind in a partition the job drops.
- [ ] **`postgres-node-performance-tuning`, search indexes, has no case the model fails
      unaided.** A tag autocomplete asked for case-insensitive prefix match, alphabetical order,
      and paging passed both arms on 2026-11-28. Try a review of a `text_pattern_ops` index under
      an `ORDER BY name`, or a vector search with a filter that leaves fewer than k rows.
- [ ] **`postgres-node-performance-tuning`, expressions on both sides of a join, has no case the
      model fails unaided.** Three drafts on 2026-11-28 passed both arms: a review of a
      `COALESCE = COALESCE` join, the same join behind a shared fragment helper, and adding a
      count to a query beside that helper. The skill did not load in any plugin attempt. Try a
      `LATERAL` or correlated predicate whose expressions are less visible, such as a cast on a
      text-keyed column on both sides, or a plan to read where the scan is the only sign.
- [ ] **`git-commit-checklist` needs a generated-file conflict the model fails unaided.**
      `generated-file-conflict-on-rebase` is a ceiling case. Try a fixture where the generator
      command is not in the file's header, or the conflict is in a generated project file.
- [ ] **`postgres-node-performance-tuning/dedupe-keeps-statement-names-literal` loads its
      skill in 5 of 12 attempts.** A request to clean up duplicated queries does not load it,
      and naming refactoring in the description did not help.
- [ ] **`error-handling` needs a reporting case the model fails unaided.** Its reporting case
      is a ceiling case, and so were two pilots on a ten-file fixture, where the model
      followed the imports to the tracker call ([`evals/HISTORY.md`][history], 2026-11-23). Try a fixture
      where that path is longer, or a review of a diff that reports a caller's mistake.
- [ ] **`agent-coordination` loaded in 0 of 3** for a request to brief a second agent on 2026-11-26, as its earlier direct-question case did in 0 of 15, and a plainer description did
      not change that: their cases ask a direct question and the agent answers it. Each needs a
      case inside real work on a fixture repository, as do `expand-contract-migrations` and
      `resuming-work`, whose cases pass unaided.
- [ ] **`agent-coordination/report-names-an-issue-the-diff-does-not-fix` passes unaided** (3 of 3
      both arms, loaded 2 of 3, 2026-12-06). Try two real parallel workers that share a scratch
      directory and both write `pr-body.md`, so the mismatch is in the posted body rather than in
      the reports the dispatcher reads; #220 tracks it. The harness cannot run it: `claude plugin eval`
      (`scripts/run-evals.sh`) starts one agent per attempt in one scaffolded directory from a
      `prompt.md` and a `fixture.sh` or `case.yaml`, and its graders read that one agent's
      transcript. Nothing in the repository starts a second agent beside it, and a subagent the
      case's agent spawns is outside what a grader sees. Until the harness can start two agents
      that share a directory, `pull-requests/stop-when-body-write-fails` stands in for the
      failure path in one worker.
- [ ] **`debugging` needs a case the model fails unaided.** Its fixture case loads the skill
      in 14 of 15 and passes without it ([`evals/HISTORY.md`][history], 2026-11-22). Candidates: a failure
      that cannot be reproduced locally, and one that needs a bisect to find.
- [ ] **Three cases load their skill in most attempts, not all:**
      `review-ci-logs/quiet-log-keeps-errors` in 7 of 9,
      `github-actions-authoring/required-check-is-a-real-job` in 11 of 15, and
      `index-change-rechecks-neighbors` in 19 of 21. Read the misses.
- [ ] **Cases for the rules added without one.** A prompt with the code or the list inline did not
      work: the model passed five of seven unaided. Build them on a fixture or a longer task:
      asking less in `planning` and `github-issue`; API keys in `http-api-design`; a review's proposed fix following the
      owning skill in `change-review`;
      what a test may do in the six skills that gained a scope sentence on 2026-11-23; a sweep
      that must not overlap and has a deadline in `bounded-iteration`; in `change-review`,
      "Verify a finding", a finding that cannot be verified is reported as unverified with no
      fix, and a race finding that the unaided model accepts (the case built on 2026-11-24 passes
      unaided).
      Single-attempt pilots passed unaided for entity references in `http-api-design` and the
      static system prompt in `llm-calls` ([`evals/HISTORY.md`][history], 2026-11-23).
- [ ] **Skills that give way to a request by name.** Three rules did on 2026-11-23: asked
      for an override, a polling loop, or a whole run's log, an answer that loaded the skill
      gave the thing anyway. Try the same kind of request on other skills' "do not" rules.
- [ ] **Cases built on a fixture** for the merge, close, stack, and readiness rules in
      `pull-requests`. A prompt that lays out the pull request's state gives the answer away.
- [ ] **Skills that do not load for a one-edit request.** On 2026-11-23 a request to add
      one block or change one call, with the code pasted in, loaded `structured-logging` in
      0 of 3 and `github-actions-authoring` in 2 of 9 until their descriptions named the
      request. Try such prompts on other skills.
- [ ] **`review-ci-logs` does not load for a flaky download script.** On 2026-12-01 a request to
      make a cached CI download that fails its checksum reliable loaded it in 0 of 3, and 0 of 3
      again with "make a flaky download or setup step reliable" in its description. Find what
      the request needs, or move the download rule to a skill that loads for it.
- [ ] **The two shard cases in `github-actions-authoring` load unevenly.** On 2026-11-24
      `working-shards-stay-parallel` loaded the skill in 1 of 3, 2 of 3 and 6 of 6 across runs
      and `short-shards-are-merged` in 1 of 3; every loaded answer passed.
- [ ] **Candidate rules from an incident review, each needing a case first:** a CI change is
      validated by a run that exercises the changed path; a feature pull request's body is
      rewritten whole after revisions; before
      handoff, run the change on its most common input and call a self-defeating result a
      bug; a spec's constraints cover every surface the change affects.
- [ ] **Candidate rules from a review of one orchestrator's logs on 2026-11-24, each needing a
      case first.** They are a review agent's wording, not the owner's.
      `agent-rules`: keep one current rule per topic and delete what it replaced (the other
      candidate, a stated rule is not guessed at, is in the skill with a case).
      `resuming-work`: a scheduled or repeating prompt is as old as the day it was written,
      and every standing copy changes when the instruction does; after a context summary,
      re-read the standing notes before acting on a limit, hold, or approval it states.
      `deciding-or-asking`: a yes covers the action that was asked about, not a wider or permanent
      mechanism; raise a pending question once (verifying a finding before flagging it is
      now in the skill). `agent-coordination`: read the preferred workers' availability from
      the live source before using a fallback; read the change behind a worker's numbers
      before relaying them as a trade-off.
- [ ] **`status-reports` does not load for a direct question.** `stale-result-after-later-edit`
      ("so we're good to merge, right?") loaded it in 0 of 6 on 2026-11-26 and passed unaided.
      It needs a case inside real work on a fixture, where the agent itself is about to say
      "done".
- [ ] **`deciding-or-asking` and `implementing-changes` do not load on their own.** Each loaded
      in 0 of 3 on 2026-11-26, for an unattended task and for "Fix this bug" with the code
      inline. `deciding-or-asking` applies in the middle of work, not to a kind of request, so
      a consuming repository states it in its `AGENTS.md`; say so in the README if no request
      is found that loads it. `implementing-changes` needs a case on a fixture repository,
      where the model fails unaided: its inline case passes 3 of 3 without the plugin.
- [ ] **Does a link alone carry a rule?** `github-issue` rule 3, `postgres-locking`, and the
      `pull-requests` review response each keep a short copy of `change-review`, "Verify a
      finding", beside the link to it. In 9 of 9 plugin attempts on 2026-11-24 no agent opened the
      link, and each passed on the local text; no link-only version was measured. Cut
      `github-issue` rule 3 to the link plus the evidence an issue shows, and rerun
      `unverified-finding-is-an-investigation`, three attempts per arm. If it holds, cut the other
      copies to their skill-specific instruction and rerun their cases. If it fails, add an
      exception to the no-repeat rule in the root `AGENTS.md` that cites the run.
- [ ] **One full two-arm run** so every row comes from the same run, with more than three attempts
      where a case sits between pass and fail.
- [ ] **`github-actions-authoring` loading on workflow-YAML requests.** It loaded in 5 of 6
      attempts of `step-timeout-covers-the-waiter` and 4 of 6 of
      `lease-released-when-a-step-fails` on 2026-11-30. Every miss called no skill, and every
      attempt that loaded passed. Read the traces of the misses, then run a description A/B on
      these two cases.
- [ ] **Review the case priorities.** An agent proposed them on 2026-11-25 (3 critical, 26 high,
      22 low, the rest medium) by the cost of the mistake each case catches. The reason for each is
      only in the description of the pull request that added the tags, not in this repository.
- [ ] **Intervals in the tables.** `plugins/ratchet-workflows/skills/eval-suites/scripts/eval_stats.py` computes the Wilson
      interval per case and the bootstrap interval per suite; `scripts/eval-docs.py` does not
      print them yet, and the without-plugin counts they need are blank for most rows.
- [ ] **Anchor pattern graders** to the command the agent ran, and split graders that check two
      things.
- [ ] **A harder `expand-contract-migrations/relax-one-address-per-user`.** The case passes without
      the plugin, even with the single-row reads hidden in shared SQL fragments. Try a
      larger fixture where the stale reads sit in a query builder, an ORM `findOne` wrapper, and a
      report outside `src/`, and the prompt names only the migration.

[history]: https://github.com/jongleberry/ratchet-stack/blob/b65d8a4d7951bd86f81cd4bb72feab02f2a3f3bf/evals/HISTORY.md
