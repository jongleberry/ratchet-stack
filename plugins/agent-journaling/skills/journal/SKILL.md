---
name: journal
description: You must load this when a build, generator, test, or command failed before it worked, or anything else cost you time - a red CI check, an unclear error, failed setup, a sandbox, permission or tool error, a slow build, a correction, review churn, an ambiguous doc, a question you asked, an abandoned approach, lost context, many tool calls. Journals it; saves a learning once its cause is verified.
---

# Journal friction

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults,
including when to record, where, and in what form.

Friction an agent routes around is invisible to the people who could remove it, and the next agent
pays for it again. Record it when it happens, in one of two places:

- **A journal entry** in `agent-blackboard`: what happened in this session, written at once, even
  before the cause is known. Someone distills entries into fixes later.
- **A learning** in `agent-learnings`: a gotcha the code does not show, saved for the files where
  it applies so the next agent finds it before it hits it. Written only once the cause is verified.

The tools' own descriptions give the argument shapes. This skill says when to write and what.

## When to journal

Something cost you time, a retry, or extra thought. Before you dig into a failure, search with
the `recall` skill once; a match is a repeat to reference, not a reason to skip the entry.

Journal when it happens, not only when reminded. Append the entry before you file an issue, open a
pull request, or write the final message about the same friction. The entry is what a later step
crowds out, and a follow-up can add the issue's link.

| Friction                                                           | Kind                 |
| ------------------------------------------------------------------ | -------------------- |
| A CI check or job failed and you looked into it                    | `ci-failure`         |
| A test failed and its error did not say why                        | `unclear-failure`    |
| Setup, install, build, or run did not work as the repository says  | `dev-setup`          |
| A tool, sandbox, permission, quota, or service needed a workaround | `tool-friction`      |
| A build, test, or CI run was slow enough to wait on or skip        | `slow-loop`          |
| A user or reviewer corrected you, or you retracted a claim         | `correction`         |
| Code, docs, or rules had two readings or contradicted each other   | `ambiguity`          |
| You asked a person something a doc or the code could have answered | `asked-human`        |
| You reverted, closed unmerged, dropped a plan, or handed work back | `abandoned-approach` |
| Review took many rounds, or a reviewer's finding was wrong         | `review-churn`       |
| After a handoff or compaction you rebuilt state nobody wrote down  | `lost-context`       |
| A workflow took far more tool calls or turns than it should have   | `roundtrips`         |

Read [frictions.md](references/frictions.md) for what each kind captures, what does not count, and
the fixes to consider.

Do not journal routine work: a typo fixed on the next try, a test you just wrote failing red before
green, a setup that worked as documented, or a question only the user could decide.

## What goes in a journal entry

- **What happened**, in a few plain sentences a person can read on their own.
- **The evidence**: the first error line verbatim, the command, the check or test, the commit, the
  versions that mattered. Not whole logs.
- **The cause**, or "unknown", or a guess labeled as one, and what you ruled out.
- **What you did**: the fix, the workaround, or nothing yet.
- **A recommendation**: the one change that would have stopped it, and where it goes ("add `docker
  compose up -d db` to README Setup", not "improve the docs"). Answer from what you have already
  seen; do not start an investigation for it. When nothing comes to mind, say so.
- **References**: files with lines, docs with sections, issues, pull requests, runs, the earlier
  entries or learnings `recall` found, and how many times it has happened.
- **A friction name** in a top-level `friction` field, such as `ci-failure:lockfile-drift` (the kind, then the cause), reused from an
  earlier entry when one names it. When an instruction caused it, name the file:
  `skill:<skill-name>` or `agents-md:<section>`, so `skill-feedback` can find it.

Write one entry per distinct cause, never one per step or attempt. Read
[blackboard.md](references/blackboard.md) for schemas, retries, follow-ups, and offline writes.

## When it is also a learning

Save a learning only when all of these hold:

1. The cause is verified, not guessed. Wait until you know it.
2. The next agent would hit it again: a misleading error and what it means, a tool or environment
   quirk, where something really lives, or a workaround and why it is needed.
3. The code, the git history, and the docs do not already show it where the next agent will look.
   An error message that names the wrong cause counts, even when reading the code reveals it.
4. It is not a rule. "Always do X" belongs in a lint rule, a test, `AGENTS.md`, or a skill; propose
   it there and say which, instead of saving a learning.

Most entries are not learnings: an outage, a slow run, a question, or a correction is evidence for
someone to fix, not a gotcha to look up. Read [learnings.md](references/learnings.md) for the shape
of a learning, the duplicate check, and fixing a learning that turned out wrong.

**Link the two records.** The learning's `source.evidence` names your blackboard session id. The
journal entry carries the learning's id in a `learningId` field. When the cause is verified at the
moment you journal, add the learning first and put its id in the entry. When you verify it later,
add the learning then and append a follow-up entry that names it and the first entry.

## Which services are connected

Each service is optional. Check which tools you have before you plan to write.

| Connected       | Write                                                                           |
| --------------- | ------------------------------------------------------------------------------- |
| Both            | Always a journal entry; a learning too when the four conditions hold; link them |
| Blackboard only | The journal entry                                                               |
| Learnings only  | The learning when the four conditions hold; otherwise nothing                   |
| Neither         | Nothing; say in your final message what you would have recorded                 |

A service that is not connected is not a failure. Do not tell the user that you skipped it, unless
neither is connected or the repository's rules name it.

When a write fails, retry it once, then say in your final message what was not recorded. Never let
recording block the task.

### When the repository's rules name what you lack

A repository may say where to record: one server, a session id the dispatcher gives, a credential.
When it names one you do not have, follow it for what it covers and this skill for the rest.

- Write what it does not cover. A rule about journal entries says nothing about learnings: save a
  learning when the four conditions hold.
- Never send the entry where the rule did not name, such as another blackboard. Never make up a
  session id, or let a tool fill in one, when the rule says ids are given. A learning's
  `source.sessionId` is not a journal session: it is your harness's own session id, when you know it.
- When more work follows the first entry, say what is missing in your next message, so the user can
  supply it while you can still record. On a short task the final message is soon enough.
- End with every entry you could not record, in full and ready to append, marked as not
  recorded.

## Never

- Never write a token, password, cookie, key, email address, customer identifier, or environment
  dump, in an entry, a learning, or any tool argument such as a search; a meaning search may be
  sent to an embedding provider. Replace a secret in an
  error line with `<redacted>`, and write home directories as `~`. Say where a value lives, never
  the value.
- Never write progress or status: no "started", "done", "opened the PR", "tests pass", or "nothing
  to report". A task with no friction records nothing.
- Never write the same friction twice: one entry and at most one learning per cause. A match from
  your own session means you already recorded it.
