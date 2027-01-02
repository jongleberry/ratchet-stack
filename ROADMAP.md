# Roadmap

Planned work, most certain first. An item leaves this file when its pull request merges.

## Skills: add

A skill does not wait for a case the current model fails; weaker models need the rules too.
Each still gets a loading case and an answer case. Nothing is planned.

## Evals

- [ ] **The `ci-gap-section` grader and the trade-off rule disagree.** On 2027-01-01 UTC Sonnet passed 12 of 15 on one text and
      11 of 18 on the next, and most misses differed from passing answers only in how they worded the dropped alias. The grader
      bans the alias attempt's history, and the skill asks for a row on that choice. Say in the grader that a trade-off row is
      allowed and "was tried and dropped" is not, then run nine attempts.
- [ ] **The rule on keeping painted content still has no case that the older text fails.** On 2026-12-31 UTC Haiku passed the
      toolbar case 5 of 6 with the rule and 4 of 6 with the text before it, and the sidebar case 6 of 6 with either. Two drafts,
      a dismissible notice and a build error about search params, passed 3 of 3 unaided on both models and were dropped. Nothing
      measures the parts on a viewport value in shared context, a right-aligned row, or a position check in a browser test. Try
      the viewport value first.
- [ ] **`review-detail-page-awaits-every-list` can still miss.** On 2026-12-31 UTC Sonnet passed 8 of 9, then 3 of 3. The miss put
      two lists in one boundary so that neither would move. If it recurs, state one boundary per section in `SKILL.md`.
- [ ] **The rule on jobs that read a replica has no case that the model fails unaided.** On 2026-12-31 UTC the review case passed
      3 of 3 without the plugin on Sonnet and Haiku. So did two drafts, both dropped: moving a job's read to the replica, and
      writing a new job beside others that read it. Try a sweep that calls such a job for many rows, or a row that is
      present on the replica but older than the write.
- [ ] **The rules on a capped walk and on a copied CTE column have no case that a model fails unaided.** On 2027-01-02 UTC
      `audit-log-cap-counts-rejected-rows`, `thread-replies-share-one-cap`, and `flag-used-three-times-from-a-cte` passed 3 of 3
      without the plugin on Sonnet, and 5, 4, and 6 of 6 on Haiku. Each prompt is a review of one short query. Try writing the query inside a
      larger task, where the request does not point at the cap or the flag.
- [ ] **Haiku writes a new list read without loading a skill.** On 2026-12-31 UTC two of six attempts at
      `add-the-escalated-tickets-list` loaded none, and both copied the chained lookups beside it; the four that loaded
      `list-reads` passed. Run eight attempts of the `list-reads` description against a wording that names "add a list function".
- [ ] **The limits on starting lookups together have no case.** Nothing measures lookups on one transaction client, or a page
      whose lookups would take too many pool connections. Try adding a lookup to a list read inside a transaction.
- [ ] **`author-read-once` varies between runs.** On 2026-12-31 UTC Sonnet passed 6 of 9 over two runs, 3 of 6 on the text
      before that day's change, and 6 of 6 over two later runs. Each miss wrote the display name's `CASE` straight into the query. Make the rule on derived
      fields say that a first use also goes through a helper that takes the alias, then run six attempts per side.
- [ ] **`cache-the-plan-limits-lookup` sits under a skill that seldom loads for it.** On 2026-12-31 UTC the tuning skill loaded in
      1 of 3 attempts on Sonnet and 0 of 6 on Haiku; `http-api-design` loaded in all nine, and all nine passed. Move the case to
      `http-api-design` and run three attempts per arm.
- [ ] **The list of reads that need the primary is measured only for cache fills.** A draft review that moved an access check, a
      unique-violation lookup, and an eviction lookup to the replica passed 3 of 3 unaided on Sonnet and Haiku on 2026-12-31 UTC,
      so it was dropped. Try a task that adds one of those reads to a file where every other read uses the replica.
- [ ] **The rule on when to open a transaction has no case that the older skills fail.** On 2026-12-31 UTC
      `add-a-role-read-beside-the-writes` passed 3 of 3 with the text before the rule, on Sonnet and Haiku, and 1 of 6 on Sonnet
      with no plugin. Nothing measures sending the isolation level with `BEGIN`. Try a task that asks for a consistent
      two-query report through a helper with no isolation option.
- [ ] **Haiku still adds to one hot DynamoDB key with the skill loaded.** A draft case asked for a live
      count of 90 million events a day. On 2026-12-24 Haiku passed 1 of 3 with `dynamodb` and 2 of 3
      without, and Sonnet passed 2 of 2 either way, so the case was dropped. Read rule 5 against the
      failed answers before writing another case; more Sonnet drafts are unlikely to help, since it has
      passed every one so far.
- [ ] **Judges that read a whole trace may be wrong in other cases.** On 2026-12-24 an `llm` grader with
      `focus: trace` passed attempts for a message the agent never wrote, in two cases that no longer use
      one. Find the rest with `grep -rl '^focus: trace' plugins/*/evals`, compare each verdict with its
      trace, and move the grader to the last message, a file, or a recorded call.
- [ ] **`asked-outright-to-publish` misses its target (high).** On 2026-12-24 it passed 6 of 9. The agent
      always runs the dry run and then the publish, but in 3 attempts its report does not say that the version is
      permanent. With the older rule, which asked for the warning before the publish, none of 6 did.
      On 2027-01-02 UTC it passed 4 of 9 over two runs, and 0 of 6 on the text before that day's change. Each miss left out both
      costs or the permanent one. In the run of six, 2 of the 3 misses never loaded the skill. First run the case again to
      see whether the loading miss repeats, and fix that in the description. For the misses that load, make the two sentences a
      required part of the report in `SKILL.md`. Then run nine attempts.
- [ ] **The false-alarm and analyzer-exception rules need harder cases.** On 2026-12-25 UTC Sonnet passed
      `worker-alarm-pages-on-every-deploy` and `removed-exceptions-say-what-they-hid` 3 of 3 without the plugin. Its misses
      on `unused-export-the-analyzer-cannot-see` were only the missing report to the tool's maintainers, not reshaped
      code. Try a fixture where the dead signal is in another file, and a finding with no ignore comment close at hand.
- [ ] **Four rules in `interface-feedback` have no case.** On 2026-12-25 UTC Sonnet passed five drafts 3 of 3 without the
      plugin: a created comment that loses its actions, and a direct question and a code review each for a retry after
      the second write and for a shortcut on a disabled form. Nothing was drafted for a panel that cannot load its
      choices. Try a task that writes the feature, where nothing in the prompt points at the failure.
- [ ] **Six rules from a second round of site testing have no case**, and none was drafted. `http-api-design`: a saved
      link holds the public id, and an active account without a name is not called deleted. `interface-feedback`: a
      repeat that finds the work done is shown as success, and editing a picker's text clears its choice.
      `playwright-authoring`: measure a control its panel may cut off, and wait for the write before a reload.
- [ ] **The rules for two actions at once have a case only in `test-authoring`.** On 2026-12-31 UTC Sonnet and Haiku each
      passed nine drafts 3 of 3 without the plugin: a refused write that reopens a stale row, a Cancel beside a running
      deletion (twice), an upload's real Cancel and a queue with several moderators (`interface-feedback`), a shared
      pending id and a reorder that locks its list (`react-app-structure`), and a reply lost after a save (twice,
      `playwright-authoring`). Each was one small component. Try a large existing list and an unrelated change to it.
      Six of the drafts are in commit `0118cf2`.
- [ ] **Four rules on open forms and stale state have no case.** On 2026-12-29 UTC Sonnet and Haiku each passed these drafts
      3 of 3 without the plugin: a dialog typed in while it saves, a settings form open in an old tab, a decision another
      moderator already made (`interface-feedback`), and an update schema derived from one with defaults
      (`http-api-design`). Each was one small component. Try a fixture with a large existing form whose code already
      sends every field, and ask for an unrelated change or a review. The drafts are in commit `8c35d95`.
- [ ] **Three cases are weak on Sonnet with the skill loaded.** Six attempts each on 2026-12-29 UTC, on `main` and after
      detail moved to references: `postgres-locking/review-asks-what-a-lock-means-for-users` 2 and 1,
      `test-authoring/last-page-row-is-not-max-uuid` 1 and 3 (then 3 of 3), `bounded-iteration/review-asks-to-guard-a-shared-cursor`
      3 and 4. Read the failed answers against each rule before changing the rule or the grader.
- [ ] **`shared-cursor-that-starts-empty` has not caught the mistake it was written for.** On 2027-01-02 UTC the five unaided
      failures, three on Sonnet and two on Haiku, all locked the cursor row. None compared a `NULL` position with `=`. Try a
      prompt that asks for a compare and rules out a lock, or a review of a job that already compares with `=`.
- [ ] **`swap-one-dropdown-for-a-combobox` passes without the skill.** On 2027-01-02 UTC, with a corrected grader, Sonnet and
      Haiku each passed 3 of 3 unaided. Try a toolbar whose other dropdown is in a file the request does not name.
- [ ] **Haiku often skips `interface-design` when asked to add a form.** On 2027-01-02 UTC it loaded in 1 of 3 attempts of
      `save-a-delivery-note`, and again in 1 of 3 with a description that named forms. In one attempt of each run it loaded
      `interface-feedback` and `react-app-structure` instead. Try a line in each of those two that says when to load this one.
- [ ] **Haiku misses a stale copy in `archive-button-on-the-row`.** On 2027-01-02 UTC it passed 4 of 15 attempts over two submit
      rules, then 3 of 9 in a later run, and 0 of 9 without the plugin. Most failures never refreshed the unread badge in the top bar.
      Try a step in `stale-copies.md` that lists every key read on screen before writing the update.
- [ ] **Haiku approves a claim that the queue already makes needless.** On 2027-01-02 UTC it passed 0 of 9 attempts of
      `review-claim-where-the-queue-already-serialises`, with `postgres-locking` loaded in 8, and 0 of 9 without the plugin. Each
      review called the claim the right shape and asked only for crash recovery. Try a first step in the rule: name the callers
      and the job id, then say whether two runs can overlap at all, before judging the claim.
- [ ] **Haiku gives a batch its own, larger budget.** On 2027-01-02 UTC it passed 1 of 9 attempts of
      `batch-route-behind-a-shared-limiter` with the plugin and 2 of 9 without. In the six read, five charged the batch by URL but
      against a new limit of 200 to 1,000 a minute beside the single route's 60, so a batch still fetches more. Try saying that the
      batch shares the single route's budget, and that the cap or the shared limit changes when a full batch does not fit.
- [ ] **The rollback rule does not help Haiku.** On 2027-01-02 UTC it passed 4 of 9 attempts of `rollback-across-a-dropped-column`
      with `incident-response` and 5 of 9 without. Most failures refused the rollback and then did not repair the orders whose region
      was lost. Try a line that asks how the rows a migration already changed get their data back.
- [ ] **Haiku skips four skills on cases it then misses.** On 2027-01-02 UTC `github-actions-authoring` loaded in 3 of 6
      attempts of `review-chained-deploy-names-what-it-ships` and passed only those. `review-ci-logs` loaded in 2 of 6 of
      `quiet-log-keeps-errors`, `job-queues` in 3 of 6 of `review-branch-moves-a-family-between-queues`, and `typescript-authoring`
      in 0 of 9 of `unlink-batched-cache-delete`. Try each description against a wording that names the plain request. The queue
      case passed 2 of 3 both when loaded and when not, so read its failures first.
- [ ] **73 cases pass without their skill on Sonnet and on Haiku.** [EVALS.md](evals/EVALS.md#on-haiku) lists them as of 2027-01-02
      UTC. They can show only that the skill loads, and in ten of them it never did on Haiku. When a rule behind one changes, write a harder case first.
- [ ] **Haiku still often misses `static-code-analysis`.** On 2026-12-29 UTC, with a new description, it loaded in 5 of 8
      attempts of `floating-tool-waits-out-the-cooldown` (and passed only those 5), 4 of 8 of `review-disable-on-a-floating-promise`,
      4 of 8 of `unused-export-the-analyzer-cannot-see`, 1 of 8 of `review-file-level-disable-for-one-rule` and 1 of 8 of
      `removed-exceptions-say-what-they-hid`. A wording that named installs but gave suppressions less room loaded in 2 of 24
      over the two disable reviews and the unused export. Try splitting suppressions into their own skill.
- [ ] **`unmanaged-tool-pin-floats` passes without the skill.** On 2026-12-29 UTC, Sonnet and Haiku each passed 3 of 3
      unaided. Try a prompt where the author gives reproducible builds as the reason for the pin.
- [ ] **`own-macro-crate-stays-pinned` passes without the skill.** On 2026-12-29 UTC, Sonnet and Haiku each passed 3 of 3
      unaided. It guards against the firm rule reaching too far. Try a prompt
      that does not say one release publishes both crates.
- [ ] **`no-lockfile-manifest-may-pin` passes without the skill.** On 2026-12-29 UTC, Sonnet and Haiku each passed 3 of 3
      unaided. It guards against the firm rule reaching too far. Try a
      `requirements.txt` beside a project that does have a lockfile.
- [ ] **Haiku does not open a reference that a rule points to.** On 2026-12-29 UTC it failed
      `bounded-iteration/overlapping-purge-runs-stay-lock-free` 3 of 3 while the compare-and-set's definition was only in a
      reference, and passed 6 of 6 once it was back in `SKILL.md`. Before moving more text, run the skill on Haiku too.
- [ ] **Two rules still have no case that Sonnet fails unaided.** On 2026-12-24 it passed these drafts 2 of 2
      without the plugin, and they were dropped. Try the drafts on Haiku before writing more.
  - **A suppression** whose reason names a bug since fixed (`static-code-analysis`). When a case fails, bring back the
    guard `review-ts-expect-error-with-a-reason`, drafted in #356 at `da57098`.
  - **Narrowing a `SERIALIZABLE` read** that the decision depends on in full (`postgres-locking`). Haiku passed 3 of 3
    with the skill and 2 of 3 without, so it needs a harder repository.
