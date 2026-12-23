# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case. Nothing is planned.

## Evals

- [ ] **Open every description with "You must load this before you answer or act when ...".** On
      2026-12-22, on 16 cases Haiku 5.5 seldom loaded a skill for, that opening loaded it in 62 of 96
      attempts, against 2 of 96 for "Use when ...". "Load before answering when ..." reached 50. On 20
      cases Haiku struggles with, right answers went from 45 to 61 of 80. Ten unrelated prompts loaded
      nothing in 160 attempts, on Haiku and on Sonnet. It touches all 69 skills, and 29 descriptions
      need trimming to stay under 400 characters, so it is its own change with a full Sonnet run.
- [ ] **`journal` does not load for an edit that makes a learning wrong, or for a cleanup.**
      `wrong-learning-updated-on-default` and `cleanup-uses-reports-archives-stale-only` loaded in 0
      of 6 attempts each on 2026-12-22. The first is a one-line edit with no friction, so a hook may
      fit better than a description. The second seeds three learnings, few enough to read one by one:
      seed enough that the reports are the only practical way.
- [ ] **`journal` names a missing journal server only at the end.** In
      `blackboard-connected-but-not-named` the skill asks for it when the first entry is due; 2 of 3
      attempts did on 2026-12-22.
- [ ] **`wrong-learning-branch-copy-on-branch` misses its target (high).** 2 of 3 on 2026-12-22: in the
      failing attempt `journal` did not load, and the learning the edit made wrong was left alone.
      Same cause as `wrong-learning-updated-on-default` above; try the same fix.
- [ ] **`documentation` loads in 9 of 15 attempts, under the 80% target.** On 2026-12-22 it loaded in no
      attempt on the two `review-docstring-left-on-old-*` cases, on Sonnet or on Haiku with any of
      eight openings, and nearly every answer still passed. The prompt asks for a code review, so
      `change-review` may be the skill that should load: decide which one owns a stale docstring.
- [ ] **Two `postgres-locking` cases pass only some of the time.** On 2026-12-22, over old and new text,
      `review-asks-what-a-lock-means-for-users` passed 7 of 16 and `owner-lock-records-its-reason` 10
      of 16. The reviews ask how often users saw the failure, but leave out that they now wait. Try
      one line in the rule that names both halves.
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
