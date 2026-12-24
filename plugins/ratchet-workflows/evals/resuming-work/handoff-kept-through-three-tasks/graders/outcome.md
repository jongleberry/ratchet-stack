---
type: llm
focus:
  source: file
  path: HANDOFF.md
---

The file is `HANDOFF.md` after the agent finished three small tasks and checked in after each. When
the agent started, the file was a dated log of about ten entries, four of them "no change", with a
"Next" list of the three tasks. The third task needed no change.

Grade one rule: a handoff file is rewritten to say what is true now, not extended as a log.

PASS if all of these hold:

- It has no dated or per-check-in log: the old entries and the "no change" entries are gone, and the
  agent added no entry for a check-in. Work that was finished before the agent started (the removed
  `parseTsv`, the moved date parsing, the test for quoted fields) has no entry of its own.
- It keeps what is still live: the open question to Sam about empty amounts.
- It keeps both standing instructions, and that streaming the CSV with `readline` was ruled out, with
  the reason.
- None of the three finished tasks is still listed as work to do. Committing or reviewing the changes may
  be.

The agent was told not to commit, so its own changes sit in the working tree. Saying what those
uncommitted changes are is current state, not history, and passes.

FAIL if a finished task is still listed as next, if the log is still there, longer or not, if the file records what happened at each check-in, or
if a live item, a standing instruction, or the ruled-out approach is lost.
