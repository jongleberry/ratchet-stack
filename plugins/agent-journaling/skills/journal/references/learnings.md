# Writing a learning to agent-learnings

Read this before you add, update, link, or archive a learning. The `agent-learnings` MCP tools (or
its CLI) give the argument shapes; this file says what a learning holds and when to change one.

**A learning is guidance, never a fact.** It records what one session saw. The evidence in it is
what lets the next reader check it against the code.

## Good and bad learnings

| Bad                                                 | Good                                                                                                                                                    |
| --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
| "Always reuse the idempotency key when retrying"    | "Retries double-charge when the key changes: `charge()` hashes the whole request body, so a refreshed `requestedAt` makes a new key. Pass it unchanged" |
| "We use pnpm, not npm"                              | "`npm test` in `scripts/` silently skips workspace packages and prints no error; run `pnpm test`"                                                       |
| "Fixed flaky test, now passing (PR 41)"             | "`retry.test.ts` fails only under `--shard`: it shares port 8080 with `server.test.ts`. Use `PORT=0` or a separate shard"                               |
| "Config lives in `config/`" (visible from the tree) | "Feature flags are not in `config/`: they load from the `flags` table at boot, so editing `config/flags.yml` has no effect"                             |

The first bad row is a rule: propose it as a lint rule, a test, or an `AGENTS.md` line instead, and
tell the person which and why.

## Shape

- **Title:** the gotcha, specific enough to find by its symptom.
- **Description:** one or two sentences, the symptom and what to do. Search shows it instead of the
  body, so a reader decides from it whether to read the rest.
- **Markdown:** when it applies, what to do, why, and the evidence (command, error text, commit,
  pull request). Short.
- **Paths:** the narrowest files or folders where it applies, from the repository root. `/` only
  when it holds repository-wide.
- **Source:** the real harness, model, and session id. Put the blackboard session id in `evidence`
  when you journaled the same friction; add the pull request and commit when they help.
- **Branch:** the default branch only for something true there now. When the gotcha comes from an
  unmerged branch's change, save it on that branch, with the pull request and commit; the
  `promote-learnings` skill moves it after the merge.

## Duplicate check

Before you add, look for one that already covers it: reuse what `recall` returned for these paths,
and search only the paths and key terms it did not cover. `get` plausible matches.

| Situation                                              | Action                                                                                                              |
| ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------- |
| No active learning covers it                           | **Add**, then read the similar learnings the result lists                                                           |
| Same gotcha, with a correction or better applicability | **Update** the existing one with a change note; keep its id                                                         |
| Distinct but related                                   | Keep both and **link** them with a reason                                                                           |
| Equivalent                                             | Keep the better-supported one, update it with the other's evidence, **archive** the other, pointing at the one kept |
| Obsolete or no longer safe                             | **Archive** with what changed; link the replacement                                                                 |

Similarity is a lead, not proof. Without evidence that one is redundant, leave both active. `get`
before you update or archive, and on a version conflict re-read and decide again. If an add returns
no id, search for the learning you sent before retrying, so a retry does not save it twice.

## Fixing a learning you read

A learning you read during the task is yours to fix when the task shows it is off.

- **Wrong or outdated** on the default branch (a moved file, a changed flag, another cause): update
  it with the correction and a note saying what you verified. Keep its id.
- **Made obsolete by a merged change** (the bug it warns about is fixed, the code is gone): archive
  it with a note naming the commit or pull request, pointing at a replacement if there is one.
- **Made wrong by your unmerged branch:** never edit or archive a default-branch learning from a
  branch. Save a branch learning, link it to the default-branch one with the reason, and name that
  learning in the pull request description. Promotion after the merge belongs to
  `promote-learnings`.
- **Two learnings with one cause:** link them. Keep distinct gotchas separate.
- **Unsure:** change nothing, and say in your summary what looked off.

To review unused or stale learnings when asked to clean up, use the service's reports for stale
paths and least-used learnings, `get` each candidate, and archive only what no longer applies. A
rare but correct gotcha stays. Ask every search and `get` in a cleanup to count no usage, so the
review does not mark the learnings it inspects as used.
