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
      cause.
- [ ] **`journal` seldom loads in the middle of a task.** On 2026-12-19 it loaded in none of 35
      with-plugin attempts over ten cases on its description, and in 4 of 25 over five cases on
      one that opens on a build, generator, test, or command that failed before it worked (kept).
      Agents fix the friction and finish without stopping to journal it. The friction Stop hook,
      removed that day, was the one trigger that did not depend on the agent remembering; decide
      what replaces it, such as a line in the consuming repository's `AGENTS.md`, before more
      description changes.
- [ ] **`resuming-work` does not load for a handoff note.** `note-says-about-to-push` passes 3 of
      3 with and without the plugin since its prompt says the checkout is not reachable, and the
      skill loaded in none.
- [ ] **Rows whose evidence is only in the deleted run log.** `evals/HISTORY.md` was deleted on
      2026-12-12; `evals/EVALS.md` cites [its last version][history] for rows measured through
      #298. When a skill's rows are rerun, record the run in its pull request and drop the
      citations to the log from that skill's notes in `evals/EVALS.md`. Once no row depends on
      it, remove the link.

[history]: https://github.com/jongleberry/ratchet-stack/blob/b65d8a4d7951bd86f81cd4bb72feab02f2a3f3bf/evals/HISTORY.md
