# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case.

- [ ] Security review, performance measurement, incident response, release notes.

## Evals

- [ ] **`github-actions-authoring/large-artifacts-compressed-once` loads its skill 3 of 8.** It
      passes on every attempt that loads (3 of 3) and 0 of 3 without the plugin. Adding "caches,
      artifacts," to the description loaded it 4 of 8 but dropped `working-shards-stay-parallel`
      from 6 of 8 to 2 of 8 (A/B on 2026-12-18), so the description is unchanged. Try a trigger
      that names passing build output between jobs, measured the same way.
- [ ] **Seldom-loading cases left after the 2026-12-18 description A/B.**
      `github-actions-authoring/cache-restore-failure-is-a-miss` loaded 3 of 6 and
      `playwright-authoring/shared-page-seed-is-global` 1 of 3 (not in that A/B).
      `infrastructure-as-code/tunable-batch-size-env-or-runtime-config` now loads 8 of 8 but
      passes 3 of 8: read its misses.
- [ ] **The journal friction hook sees no failed call.** On 2026-12-18, with the hook from #327
      installed, `journal` loaded in none of its cases. The case
      `failed-commands-get-journaled` puts the friction in commands that fail, yet its six traces
      hold no failed tool call: agents run `npm run build 2>&1 | tail -30`, whose pipe exits 0, and
      read the generator's source before running it. A hook that counts failed calls cannot see
      this. Decide what else marks friction (an error line in a call's output, a command run
      again after an edit) before changing the hook.
- [ ] **`dynamodb` needs cases the model fails unaided.** On 2026-12-18 Sonnet passed every
      drafted defect case 3 of 3 without the plugin, so the skill ships with one,
      `orders-endpoint-reads-one-page`, as its loading check. Candidates for harder cases: a GSI
      read that must see its own write, a hot partition key, TTL on the current-state item, and
      capacity measured across pages. A revived `ADD` credit case requires a durable
      `REFUND#<id>` record or an equivalent condition; a `ClientRequestToken` alone stops a
      repeat for only ten minutes.
- [ ] **`deciding-or-asking/unattended-task-takes-settled-choices` loads 0 of 3.** Its misses
      skip the recommendation on the one irreversible item. The other five misses of the
      2026-12-18 pre-split rerun met their target after skill fixes that day; none had a harness
      cause. Until that day the eval HOME's `npm` failed (a version manager's shim), so a row from
      before 2026-12-19 whose case runs `npm` may understate its pass rate: rerun those.
- [ ] **Misses left after the 2026-12-18 rerun.** `resuming-work/note-says-about-to-push` loads
      1 of 3; `pull-requests/stop-when-body-write-fails` passes 2 of 3. Read each trace and decide
      whether the case, the grader, or the skill is wrong. `planning/plan-verification-commands`
      passed 3 of 9 after the `planning` description changed and 4 of 6 before it: rerun both
      sides before reading more into it.
- [ ] **Rows whose evidence is only in the deleted run log.** `evals/HISTORY.md` was deleted on
      2026-12-12; `evals/EVALS.md` cites [its last version][history] for rows measured through
      #298. When a skill's rows are rerun, record the run in its pull request and drop the
      citations to the log from that skill's notes in `evals/EVALS.md`. Once no row depends on
      it, remove the link.

[history]: https://github.com/jongleberry/ratchet-stack/blob/b65d8a4d7951bd86f81cd4bb72feab02f2a3f3bf/evals/HISTORY.md
