# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case.


## Evals

- [ ] **Haiku seldom loads a skill.** On 2026-12-22, on the cases Sonnet passes without the plugin,
      Haiku 5.5 loaded the code plugin's skills in 17 of 66 attempts, and 19 of 41 backend cases
      never loaded theirs. Where a skill loaded in all three attempts it often decided the answer
      (`two-windows-one-script`, `partner-webhook`, and `recently-viewed-keeps-its-own-store`: 3 of 3
      with, 0 of 3 without). Try the descriptions on Haiku: measure loading alone, six attempts a
      case, on the cases that never loaded.
- [ ] **`recall` searches a failure by path, not by its error text.**
      `failing-test-searches-learnings-only` failed 9 of 9 attempts on 2026-12-22 with the skill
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
- [ ] **`review-runbook-wall-of-text` misses the jargon.** 0 of 3 on 2026-12-22 with the skill loaded:
      the reviews never ask for "reaper", "DLQ", or "RPO" to be defined.
- [ ] **No `postgres-locking` case shows the limit of narrowing a `SERIALIZABLE` read.** A case for
      this limit of the narrowing rule passed in both arms on 2026-12-22 and was dropped. It needs a
      repository where the reader has to find that the decision depends on the whole set.
- [ ] **`dynamodb` needs cases the model fails unaided.** On 2026-12-18 Sonnet passed every
      drafted defect case 3 of 3 without the plugin, so the skill ships with one,
      `orders-endpoint-reads-one-page`, as its loading check. Candidates for harder cases: a GSI
      read that must see its own write, a hot partition key, TTL on the current-state item, and
      capacity measured across pages. A revived `ADD` credit case requires a durable
      `REFUND#<id>` record or an equivalent condition; a `ClientRequestToken` alone stops a
      repeat for only ten minutes.
- [ ] **No `resuming-work` case reproduces a handoff that grows by appending.** In
      `update-the-running-handoff` on 2026-12-21, all 16 attempts without the rule (8 on the old
      text, 8 with no plugin) already replaced the log when asked for the whole file; they failed
      on entries for finished work. Try a fixture where the agent edits the file during several
      check-ins of other work, one with nothing changed, and grade the file's size and entries.
- [ ] **No suppression case fails without the plugin.** On 2026-12-20 the three
      `static-code-analysis` suppression cases passed 3 of 3 unaided. Try a suppression in a
      config file (a rule turned off for a whole directory) or one whose reason names a bug since
      fixed upstream. Then bring back the guard `review-ts-expect-error-with-a-reason` (a justified
      `@ts-expect-error` is left alone), drafted in #356 at `da57098` and held back because no
      failing case stood beside it.
