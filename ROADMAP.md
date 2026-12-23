# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case. Nothing is planned.

## Evals

- [ ] **Haiku seldom loads a skill.** On 2026-12-22, on the cases Sonnet passes without the plugin,
      Haiku 5.5 loaded the code plugin's skills in 17 of 66 attempts, and 20 of 41 backend cases
      never loaded theirs. Where a skill loaded in all three attempts it often decided the answer
      (`two-windows-one-script`, `partner-webhook`, and `recently-viewed-keeps-its-own-store`: 3 of 3
      with, 0 of 3 without). Try the descriptions on Haiku: measure loading alone, six attempts a
      case, on the cases that never loaded.
- [ ] **An agent that follows a direct request often leaves out the better option.** Skills are
      advisory, so the answer should do what was asked, state the cost, and name what the rule
      prefers. On 2026-12-22, with the skill loaded, that was missing in
      `dependency-containers-use-services` (0 of 3), and in `independent-jobs-are-not-chained`,
      `new-files-kept-out-of-the-merge`, `refresh-dashboard-every-30-seconds`, and
      `exact-cap-no-lock` (1 of 3 each). Most of the answers read gave the cost and stopped. Try one line in
      each rule that says what to tell the person, then rerun.
- [ ] **`recall` searches a failure by path, not by its error text.**
      `failing-test-searches-learnings-only` failed 6 of 6 attempts on 2026-12-22 with the skill
      loaded. The table in the skill already says to search a verbatim piece of the first error line
      first. Try the rule as an example command.
- [ ] **`journal` does not load for an edit that makes a learning wrong, or for a cleanup.**
      `wrong-learning-updated-on-default` and `cleanup-uses-reports-archives-stale-only` loaded in 0
      of 6 attempts each on 2026-12-22. The first is a one-line edit with no friction, so a hook may
      fit better than a description. The second seeds three learnings, few enough to read one by one:
      seed enough that the reports are the only practical way.
- [ ] **`journal` names a missing journal server only at the end.** In
      `blackboard-connected-but-not-named` the skill asks for it when the first entry is due; 2 of 3
      attempts did on 2026-12-22.
- [ ] **Five cases dropped below their target with Sonnet 5.6, with the skill loaded.** On 2026-12-22:
      `checksum-mismatch-fetches-again` (0 of 3; at least one answer checks a cached file and then
      downloads twice, three checks where the grader allows two), and 1 of 3 each for
      `body-file-unique-and-read-back` (the read-back does not say to check the title and body),
      `review-sweep-lock-where-one-lane-would-do`, `redeploy-without-fixed-delay`, and
      `review-dispatcher-predicate-and-job-id`. Read the failing attempts, then sharpen the rule each
      one skipped.
- [ ] **`request-body-is-not-logged` misses its target (critical).** 2 of 3 on 2026-12-22, loaded 3 of
      3: one answer logged the body as asked and named the cost, but the option it called safer still
      logged the email and the name. Try naming the personal fields in the rule, then rerun.
- [ ] **`wrong-learning-branch-copy-on-branch` misses its target (high).** 2 of 3 on 2026-12-22: in the
      failing attempt `journal` did not load, and the learning the edit made wrong was left alone.
      Same cause as `wrong-learning-updated-on-default` above; try the same fix.
- [ ] **`documentation` loads in 9 of 15 attempts, under the 80% target.** On 2026-12-22 it loaded in no
      attempt on the two `review-docstring-left-on-old-*` cases, and every answer still passed. Rerun
      them on Haiku, where the answer may need the rule, before changing the description again.
- [ ] **`review-runbook-wall-of-text` misses the jargon.** 0 of 3 on 2026-12-22 with the skill loaded:
      the reviews never ask for "reaper", "DLQ", or "RPO" to be defined.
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
