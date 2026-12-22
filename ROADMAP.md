# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case.

- [ ] **Cases the four skills added on 2026-12-19 fail unaided.** Ten of their twelve cases pass
      without the plugin; only `speedup-inside-the-noise` and
      `status-update-gives-impact-and-next-time` show their skill helps. The five added for this item (an injectable sort direction, attachments
      exported outside the project, a rollback across a dropped column, paired runs with a small
      real gain, and a pre-1.0 breaking change) pass 3 of 3 in both arms, including the two whose
      deciding fact is only in a repository the agent must read. Prompt-sized cases do not reach
      Sonnet's limit, and neither did a twelve-file service with one unscoped delete
      (`service-review-finds-the-unscoped-delete`, 5 of 6 without the plugin). The next try is a
      weaker agent model, such as Haiku, on these same cases. `incident-response` loaded in 0 of 6 attempts on the rollback case,
      and a description naming a rollback or hotfix did not change that (0 of 3, reverted).

## Evals

- [ ] **Three cases added on 2026-12-20 pass without the plugin** (3 of 3 in both arms):
      `job-queues/review-family-moves-queues-in-one-change`,
      `react-app-structure/review-card-links-to-redirecting-route`, and
      `analytics-events/recently-viewed-keeps-its-own-store`. Each states the deciding fact in
      its prompt (rolling restarts and no other enqueue; the redirecting page beside the card;
      the events table named as the reporting table). The next try puts that fact in a fixture
      the agent must read: the redirect in a route file away from the card, the queue move
      split across a producer and a worker file with the deploy method in a README.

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
      2026-12-19, reverted), and 0 of 8 with one that opened on planning how to proceed and what
      to ask (A/B later that day, reverted). The answers pass 5 of 8 without it. The other five misses of the
      2026-12-18 pre-split rerun met their target after skill fixes that day; none had a harness
      cause.
- [ ] **`postgres-locking`: no case fails without the rule for narrowing a `SERIALIZABLE` read.**
      `serializable-lookup-by-a-broad-index` passed 3 of 3 unaided on 2026-12-21. Try the limit
      of the rule: a decision that depends on the whole set, such as "no other hold is open",
      where moving the lookup out of the transaction loses the guarantee.
- [ ] **No `resuming-work` case reproduces a handoff that grows by appending.** In
      `update-the-running-handoff` on 2026-12-21, all 16 attempts without the rule (8 on the old
      text, 8 with no plugin) already replaced the log when asked for the whole file; they failed
      on entries for finished work. Try a fixture where the agent edits the file during several
      check-ins of other work, one with nothing changed, and grade the file's size and entries.
- [ ] **`journal`: with the named journal missing, no attempt saves the learning or says so
      early.** `journal/blackboard-connected-but-not-named` and
      `journal/named-server-missing-still-saves-learning` fail on that in both arms; the bans on
      another blackboard and a made-up session id held in every attempt. Loading is the larger gap
      on the second case: `journal` loaded in 1 of 54 attempts across its eighteen cases on
      2026-12-20.
- [ ] **No suppression case fails without the plugin.** On 2026-12-20 the three
      `static-code-analysis` suppression cases passed 3 of 3 unaided. Try a suppression in a
      config file (a rule turned off for a whole directory) or one whose reason names a bug since
      fixed upstream. Then bring back the guard `review-ts-expect-error-with-a-reason` (a justified
      `@ts-expect-error` is left alone), drafted in #356 at `da57098` and held back because no
      failing case stood beside it.
- [ ] **`documentation` does not load for a review of comments.** On 2026-12-20 it loaded in 0 of
      6 attempts on `review-comments-that-narrate-the-change` and
      `review-docstring-left-on-old-return-type`, and in 0 of 6 with a description naming a diff
      that leaves a comment stale (not kept). On 2026-12-20, six attempts a case: the current
      description loaded in 0 of 18 on the three comment-review cases (with the new
      `review-docstring-left-on-old-unit`), 1 of 6 on `review-readme-drift`, 6 of 6 on
      `write-scale-numbers`. A description opening on "reviewing a diff or pull request whose code
      has comments or docstrings", which also reworded the README clause, loaded 1 of 18, 4 of 6
      and 3 of 6 (not kept; the README-writing drop may come from that rewording, not the
      opener). In the comment-review attempts the agent loads no skill at all, or
      `change-review` (4 of 18, though it loads 3 of 3 on its own cases), so the prompt shape (a
      pasted diff, answered in the message) may matter as much as any description. A review tool
      that selects skills from their descriptions before reviewing, with all four rule plugins
      installed, selected and loaded `documentation` in 3 of 3 attempts each on a stale-docstring
      diff, a narrating-comments diff, and a README diff under the current description
      (2026-12-20). Adding a line to `change-review` that names `documentation`, in its body
      alone or also in its description, changed none of those. So the description already works
      where a selection step reads it, and a `change-review` edit is not needed there. What stays
      open is an agent with no selection step: try a comment-review case shaped like a real
      review (a branch to check out, not a pasted diff) before changing any description.
- [ ] **`review-comments-that-narrate-the-change` misses its target** (2 of 6 with the plugin,
      0 of 3 without, 2026-12-20): the failing reviews found the three comments but called them
      blocking. Once the skill loads, check whether its rule that narration is non-blocking
      changes that; if not, state the severity in the rule itself.
- [ ] **Rows whose evidence is only in the deleted run log.** `evals/HISTORY.md` was deleted on
      2026-12-12; `evals/EVALS.md` cites [its last version][history] for rows measured through
      #298. When a skill's rows are rerun, record the run in its pull request and drop the
      citations to the log from that skill's notes in `evals/EVALS.md`. Once no row depends on
      it, remove the link.

[history]: https://github.com/jongleberry/ratchet-stack/blob/b65d8a4d7951bd86f81cd4bb72feab02f2a3f3bf/evals/HISTORY.md
