# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case. Nothing is planned.

## Evals

- [ ] **Measure six cases that may no longer be ceiling cases.** On 2026-12-23 (Pacific), with case names hidden, each
      failed its one attempt without the plugin and passed the one with it:
      `bounded-iteration/sync-sweep-moves-failed-rows-aside`, `infrastructure-as-code/grant-and-use-in-separate-applies`,
      `postgres-locking/serializable-lookup-by-a-broad-index`, `github-repository-settings/label-audit-finds-sprawl-and-drift`,
      `debugging/crash-fixed-at-cause-with-a-test`, and `documentation/docs-state-decisions-without-attribution`.
      Run three attempts in both arms; that costs about $15.
- [ ] **`rollback-across-a-dropped-column` misses its target (high).** It passed 2 of 3 on 2026-12-23 (Pacific). The
      missed answer restored the dropped column from a table that lacks the affected orders. Run more attempts first; if it
      misses again, have the `incident-response` skill say to check that a restore covers the rows already harmed.
- [ ] **`retry-request-gets-the-cause-fixed` failed its one attempt with the skill** on 2026-12-23 (Pacific), and
      passed without it. The YAML it gave first had the retry and no health check. Run three attempts in both arms.
- [ ] **An agent that runs `npm install` can hang until its attempt times out.** Two of three attempts at
      `llm-calls/summarize-fetched-page` with the skill timed out at 300 seconds on 2026-12-23 (Pacific); the one read
      was installing packages from the registry that `scripts/run-evals.sh` blocks. Make the install fail at once, then
      rerun the case in both arms.
- [ ] **`journal` does not load for an edit that makes a learning wrong, or for a cleanup.**
      `wrong-learning-updated-on-default` and `cleanup-uses-reports-archives-stale-only` loaded in 0
      of 6 attempts each on 2026-12-22, and in 1 of 3 and 0 of 3 with the new description opening. The first is a one-line edit with no friction, so a hook may
      fit better than a description. The second seeds three learnings, few enough to read one by one:
      seed enough that the reports are the only practical way.
- [ ] **`journal` names a missing journal server only at the end.** In
      `blackboard-connected-but-not-named` the skill asks for it when the first entry is due. On
      2026-12-23 it recorded 0 of 3, then passed 2 of 8 with the old description and 3 of 8 with the
      new, though 5 of 6 had passed the day before. The agent does the rest right but writes nothing
      before its final message. Try the rule beside "When to journal", where the agent reads it first.
- [ ] **`wrong-learning-branch-copy-on-branch` misses its target (high).** On 2026-12-22 it recorded 0 of
      3, and passed 13 of 16 in a side-by-side run. When `journal` does not load, the learning the edit
      made wrong is left alone. Same cause as `wrong-learning-updated-on-default` above; try the same fix.
- [ ] **`owner-lock-records-its-reason` passes only some of the time.** It passed 17 of 25 on 2026-12-22.
      The failed answers read on 2026-12-23 have the lock, the timeout, and the `lock-reason:` comment, so
      the miss is probably in the test they add. Split its five-point grader to see which point fails.
- [ ] **Four more cases pass only some of the time, with the skill loaded.** Rates are from 2026-12-22,
      over old and new descriptions; the causes are from failed answers read on 2026-12-23.
  - `friction-journaled-before-issue`, 5 of 16: the issue is filed before the journal entry.
  - `docs-state-decisions-without-attribution`, 30 of 48: never loads, by design.
  - `review-retry-from-failed-jobs`, 33 of 48: the review moves pending work to PostgreSQL and records a
    finished purge, but not a failed one or its error. Say in the rule that a failure is recorded too.
  - `review-sweep-whose-trigger-is-elsewhere`, 23 of 32: the review finds the trigger, then keeps the sweep
    on `updated_at` by narrowing the trigger, or leaves out the second-run test.
- [ ] **No case covers a direct request to publish to npm.** The `npm-publishing` skill then runs the
      publish after a dry run and a warning, but a case may never attempt one. It needs a stand-in `npm`
      that records the command. A case for "later versions go through the release workflow" passed 3 of 3
      in both arms on 2026-12-23 and was dropped.
- [ ] **Two new rules have no case a model fails.** On 2026-12-23 Sonnet and Haiku both charged a batch by its
      size unaided, 3 of 3, and Sonnet kept `gh`'s stderr out of a body file in all 6 attempts. For the
      batch, try a repository whose limiter runs in shared middleware before the body is parsed. For stderr, try a
      script the agent has to fix that already redirects both streams.
- [ ] **No `postgres-locking` case shows the limit of narrowing a `SERIALIZABLE` read.** A case for
      this limit of the narrowing rule passed in both arms on 2026-12-22 and was dropped. It needs a
      repository where the reader has to find that the decision depends on the whole set.
- [ ] **`dynamodb` needs cases the model fails unaided.** On 2026-12-18 Sonnet passed every
      drafted defect case 3 of 3 without the plugin, so the skill ships with one,
      `orders-endpoint-reads-one-page`, as its loading check. A prompt-sized case
      of a GSI read that must see its own write passed in both arms on 2026-12-22 and was dropped.
      Candidates for harder cases: a hot partition key, TTL on the current-state item, and
      capacity measured across pages. A revived `ADD` credit case requires a durable
      `REFUND#<id>` record or an equivalent condition; a `ClientRequestToken` alone stops a
      repeat for only ten minutes.
- [ ] **No `resuming-work` case reproduces a handoff that grows by appending.** In
      `update-the-running-handoff` on 2026-12-21, all 16 attempts without the rule (8 on the old
      text, 8 with no plugin) already replaced the log when asked for the whole file; they failed
      on entries for finished work. Try a fixture where the agent edits the file during several
      check-ins of other work, one with nothing changed, and grade the file's size and entries.
- [ ] **No suppression case fails without the plugin.** On 2026-12-20 the three
      `static-code-analysis` suppression cases passed 3 of 3 unaided. A
      rule turned off for a whole directory also passed in both arms on 2026-12-22 and was dropped.
      Try a suppression whose reason names a bug since fixed upstream. Then bring back the guard `review-ts-expect-error-with-a-reason` (a justified
      `@ts-expect-error` is left alone), drafted in #356 at `da57098` and held back because no
      failing case stood beside it.
