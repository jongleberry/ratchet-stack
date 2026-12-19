# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case.

- [ ] **Harder cases for the four skills added on 2026-12-19.** Six of their eight cases pass
      without the plugin: `security-review` both, `release-notes` both,
      `incident-response/roll-back-before-debugging`, and
      `performance-measurement/profile-before-caching`. Candidates: an authorization check that
      holds on the route but not on a bulk or export path; a token compared with `===`; release
      notes for a pre-1.0 package whose breaking change takes the minor; a status update while the
      cause is known but unfixed; a profiling request where the slow part is not the one the user
      names. `security-review` loaded in only 2 of 6 attempts and `performance-measurement` in 3 of
      6: measure a description that names "security pass", and one that names a slow endpoint or
      job.

## Evals

- [ ] **Two `github-actions-authoring` neighbors lost loads to the 2026-12-19 description.**
      Naming a failing job's cache or artifacts raised the skill's loading from 19 to 25 of 36
      attempts over six cases, but `uploads-are-not-one-job-each` and `short-shards-are-merged`
      each fell from 4 of 4 to 2 of 4, and `uploads-are-not-one-job-each` now misses. Rerun both
      at 8 attempts before changing the description again.
- [ ] **`infrastructure-as-code/tunable-batch-size-env-or-runtime-config` loads 8 of 8 but passes
      3 of 8.** Read its misses.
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
- [ ] **`deciding-or-asking` does not load for unattended work.** In
      `unattended-task-takes-settled-choices` it loaded in 0 of 8 attempts with its description
      and 0 of 8 with one that opened on being handed a task to work through alone (A/B on
      2026-12-19, reverted). The answers pass 5 of 8 without it. The other five misses of the
      2026-12-18 pre-split rerun met their target after skill fixes that day; none had a harness
      cause. Until that day the eval HOME's `npm` failed, and four cases that run it matched their
      rows when rerun; the `journal` and `recall` cases that run it wait on the hook work.
- [ ] **`resuming-work` does not load for a handoff note.** `note-says-about-to-push` passes 3 of
      3 with and without the plugin since its prompt says the checkout is not reachable, and the
      skill loaded in none.
- [ ] **Rows whose evidence is only in the deleted run log.** `evals/HISTORY.md` was deleted on
      2026-12-12; `evals/EVALS.md` cites [its last version][history] for rows measured through
      #298. When a skill's rows are rerun, record the run in its pull request and drop the
      citations to the log from that skill's notes in `evals/EVALS.md`. Once no row depends on
      it, remove the link.

[history]: https://github.com/jongleberry/ratchet-stack/blob/b65d8a4d7951bd86f81cd4bb72feab02f2a3f3bf/evals/HISTORY.md
