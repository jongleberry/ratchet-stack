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
- [ ] **The agent-journaling suite does not load.** On 2026-12-18, with the friction Stop hook,
      `journal` still loaded in none of its 16 cases and 15 missed their target; 3 of the 6
      `recall` cases missed. The hook fires only on failed tool calls, and these cases put the
      friction in a misleading message from a call that succeeds. Add a case whose friction is
      failed calls (a command that fails twice on a real cause before a fix) to measure the hook,
      and decide whether friction in output needs its own trigger.
- [ ] **`dynamodb` needs cases the model fails unaided.** On 2026-12-18 Sonnet passed every
      drafted defect case 3 of 3 without the plugin, so the skill ships with one,
      `orders-endpoint-reads-one-page`, as its loading check. Candidates for harder cases: a GSI
      read that must see its own write, a hot partition key, TTL on the current-state item, and
      capacity measured across pages. A revived `ADD` credit case requires a durable
      `REFUND#<id>` record or an equivalent condition; a `ClientRequestToken` alone stops a
      repeat for only ten minutes.
- [ ] **Misses from the 2026-12-18 pre-split rerun.** These met their target before and miss
      now, with the plugin: `github-ci-operations/stuck-runs-on-main-are-left-alone` 2 of 3,
      `github-issue/one-off-work-gets-a-milestone-not-a-label` 1 of 3,
      `llm-calls/new-tool-clamps-through-one-helper` 1 of 3,
      `native-app-architecture/inbox-ends-on-the-flag` 1 of 3, and
      `technical-writing/proposal-for-two-audiences` 1 of 3; `deciding-or-asking/unattended-task-takes-settled-choices`
      still misses (1 of 3, loaded 0 of 3). Several answers say they edited or ran nothing: read
      the traces for a harness cause, such as the eval HOME's unreadable `.bashrc`, before
      changing a skill.
- [ ] **Misses left after the 2026-12-18 rerun.** `planning/plan-handoff-self-contained` loads
      3 of 3 but passes 0 of 3; `resuming-work/note-says-about-to-push` loads 1 of 3;
      `pull-requests/stop-when-body-write-fails` passes 2 of 3. Read each trace and decide whether
      the case, the grader, or the skill is wrong. `planning/plan-verification-commands` passed
      3 of 9 after the `planning` description changed and 4 of 6 before it: rerun both sides
      before reading more into it.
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
