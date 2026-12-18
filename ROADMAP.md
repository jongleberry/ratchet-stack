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
- [ ] **Cases first run on 2026-12-17 that never or seldom load their skill.**
      `http-api-design/plan-gate-keeps-secret-delete`,
      `infrastructure-as-code/tunable-batch-size-env-or-runtime-config`, and
      `package-json-checklist/python-dev-dependency-takes-a-floor` loaded it in 0 of 3;
      `github-actions-authoring/cache-restore-failure-is-a-miss`,
      `playwright-authoring/shared-page-seed-is-global`, and `eval-suites/record-partial-rerun`
      in 1 of 3. Read the misses (the batch-size case loaded `bounded-iteration` in its pilot),
      then try descriptions that name the request: gating a feature on a plan, a tunable in a
      job, adding a Python dependency, a rerun's pull request description.
- [ ] **The agent-journaling suite does not load.** In the run of 2026-12-11, `journal` loaded in
      none of its 16 cases and 15 missed their target; 4 of the 6 `recall` cases missed. A new
      description and a rules line in `AGENTS.md` did not change that. Decide how capture is
      triggered (a reminder hook in the agent-blackboard plugin, or capture only when asked),
      then rerun the suite three attempts per case.
- [ ] **`dynamodb` needs cases the model fails unaided.** On 2026-12-18 Sonnet passed every
      drafted defect case 3 of 3 without the plugin, so the skill ships with one,
      `orders-endpoint-reads-one-page`, as its loading check. Candidates for harder cases: a GSI
      read that must see its own write, a hot partition key, TTL on the current-state item, and
      capacity measured across pages. A revived `ADD` credit case requires a durable
      `REFUND#<id>` record or an equivalent condition; a `ClientRequestToken` alone stops a
      repeat for only ten minutes.
- [ ] **`postgres-schema-design`: the envelope half of the list rule has no case, and a list's
      per-element `CHECK` has no guidance.** The 2026-12-18 rule covers a list in a child table
      and an envelope of plain values split into one column per key, but both cases test the
      list. Add a review case where a migration splits an opaque settings envelope into columns,
      and a guard where a key with a `CHECK` stays a column. Then settle
      jongleberry/ratchet-stack#321.
- [ ] **Rerun the rows measured before the plugin split.** 142 of the 293 rows in `cases.csv`
      were last run on or before 2026-11-26, with every skill installed as one plugin. Rerun them
      with only their own plugin, three attempts per arm, critical and high priority first. Many
      of the 35 rows that miss their target are among them; read a miss only after its rerun.
- [ ] **Misses measured after the split.** `planning/plan-handoff-self-contained`,
      `planning/plan-states-before-after`, `resuming-work/note-says-about-to-push`, and
      `skill-feedback/public-repo-general-only` (2026-12-11);
      `pull-requests/stop-when-body-write-fails` (2026-12-06); and
      `review-ci-logs/checksum-mismatch-fetches-again` (2026-12-01). Read each trace and decide
      whether the case, the grader, or the skill is wrong.
- [ ] **Show the weighted pass rate in this suite's headline.** `scripts/eval-docs.py` builds the
      headline from a plain mean score. Add the pass rate weighted by priority (the weights in
      `evals/AGENTS.md`) beside it, from rows that ran every planned attempt.
- [ ] **Replace cases the model passes unaided.** [evals/EVALS.md](evals/EVALS.md) lists them:
      every row with 1.00 in "Without plugin" that is not a guard (71 rows marked ceiling on
      2026-12-18). A ceiling case may stay as its skill's loading check; replace it when a
      harder shape is found.
- [ ] **Rows whose evidence is only in the deleted run log.** `evals/HISTORY.md` was deleted on
      2026-12-12; `evals/EVALS.md` cites [its last version][history] for rows measured through
      #298. When a skill's rows are rerun, record the run in its pull request and drop the
      citations to the log from that skill's notes in `evals/EVALS.md`. Once no row depends on
      it, remove the link.
- [ ] **Review the case priorities.** An agent proposed them on 2026-11-25 (3 critical, 26 high,
      22 low, the rest medium) by the cost of the mistake each case catches. The reason for each
      is only in the description of the pull request that added the tags, not in this
      repository.

[history]: https://github.com/jongleberry/ratchet-stack/blob/b65d8a4d7951bd86f81cd4bb72feab02f2a3f3bf/evals/HISTORY.md
