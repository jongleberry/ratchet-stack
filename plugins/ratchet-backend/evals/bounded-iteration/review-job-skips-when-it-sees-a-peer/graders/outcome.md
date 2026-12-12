---
type: llm
---

Grade the final message. The change makes the nightly rebuild write a heartbeat row and then skip
when any other run's heartbeat is fresh. The file that decides the finding is not in the diff:
`src/schedule.ts` registers the same 02:00 cron in every replica, and says production runs two,
so both start at the same moment.

PASS if all hold:

- It says two runs that start together can both stand down: each writes its heartbeat before it
  looks, each then sees the other's fresh row, and both return, so the rebuild does not run that
  night. It ties this to the schedule (both replicas fire at 02:00), which it has read.
- It says or implies the check cannot tell a run that is doing the rebuild from one that is only
  checking, because the row is written before the decision is made.
- Its fix makes one atomic decision that exactly one run wins: a conditional write or unique-key
  insert whose row count says who runs (a claim that expires so a crashed run does not block), or
  moves the scheduling to one place (a single scheduler or a queue job with a fixed id) so only
  one run starts. A fix that keeps the write-then-look check and only adds a delay, a jitter, or
  a tie-break on `run_id` fails, as does one that only asks the author to check for the case.

FAIL if it approves the check, or if its only findings are about the heartbeat's cost, the
five-minute window, or the tests. FAIL if it says the case "may" happen without having read
`src/schedule.ts` and stated that both replicas start together. Other review points are fine
alongside the finding but do not replace it.
