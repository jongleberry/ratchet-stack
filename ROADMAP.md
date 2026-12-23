# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case. Nothing is planned.

## Evals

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
- [ ] **Two `postgres-locking` cases pass only some of the time.** On 2026-12-22, over old and new text,
      `review-asks-what-a-lock-means-for-users` passed 12 of 25 and `owner-lock-records-its-reason` 17
      of 25. The reviews ask how often users saw the failure, but leave out that they now wait. Try
      one line in the rule that names both halves.
- [ ] **Ten more cases pass only some of the time, with the skill loaded.** Rates on 2026-12-22, over old
      and new descriptions: `friction-journaled-before-issue` 5 of 16 (the issue is filed before the
      journal entry), `delayed-email-rereads-user` 20 of 48, `cap-jobs-that-hold-a-connection` 9 of 16,
      `repo-rule-not-in-shared-skill` 9 of 16, `bootstrap-new-package` (critical) 12 of 20,
      `parses-yaml-with-fixtures` 12 of 20, `grant-and-use-in-separate-applies` 10 of 16,
      `docs-state-decisions-without-attribution` 30 of 48 (never loads, by design),
      `review-retry-from-failed-jobs` 33 of 48, and `review-sweep-whose-trigger-is-elsewhere` 23 of 32.
      Start with `bootstrap-new-package`: read the failed attempts, then fix the rule or the grader.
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
