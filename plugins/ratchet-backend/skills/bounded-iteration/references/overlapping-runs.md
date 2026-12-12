# Overlapping runs

Rule 6 of the skill. Read it before writing or reviewing a job that must not run twice at once,
or one that checks for another of its kind and skips when it finds one.

**Runs that must not overlap do not start.** Whether runs may overlap depends on what the sweep
does: overlapping runs of an idempotent sweep only repeat work, but runs that together overload
the database or an upstream must be kept apart. When they must not overlap, and nothing needs a
run to finish by a deadline, do not start a new run while one is active: the job that starts a
run first checks the queue for a waiting, delayed, or active job of a run in progress, and does
nothing when it finds one. Give the starter its own job name, or mark the jobs that continue a
run, so the check can tell them apart. It does not count itself or another starter, or two
starters would each defer to the other and no run would start. The run stays a chain of capped
jobs with its own position. Do not fold it into one long job, move the position into a shared
row, or take a lock to keep runs apart. A second run that slips past the check only repeats
work. When something does need a run to finish by a deadline, what to do depends on the feature;
most likely, add capacity, or concurrency inside the run, so it finishes in time.

## A check that sees other checkers

The check above counts only a run in progress. A job that instead writes a "running" or heartbeat
row and then stands down when it sees another one counts the other checkers, and fails two ways:

- **Two that check at the same moment both stand down.** Each writes a "running" or heartbeat row,
  then looks for another one: each finds the other's row, both skip, and the work never runs. A
  check counts neither a row the checkers write nor a queue job the checker added itself.
- **The check cannot tell a peer from a checker.** A fresh row means "someone is doing the work"
  only when the one who wrote it won the right to do it. A row written before that is decided
  looks the same from an actor that is only checking.

Before calling the race real or impossible, find what starts the job, usually outside the change:
a cron registered in every replica or process, a retry, a manual trigger, a deploy hook. Name the
starts that coincide, and how often, in the finding.

Check the queue as above when the run is a queue job. When there is no queue to check, such as a
cron registered in every replica, make exactly one proceed with a single conditional write that
one starter wins, and read the row count: `UPDATE ... SET run_id = $mine, claimed_at = now() WHERE job = $1 AND (run_id IS NULL OR
claimed_at < now() - interval '...') RETURNING run_id`, or `INSERT ... ON CONFLICT DO NOTHING` on
a unique key. The winner runs and the loser stands down. This is a conditional write, not a lock
([postgres-locking](../../postgres-locking/SKILL.md)): nothing is held while it runs.

- The claim expires, longer than the longest run, so a winner that crashed does not stop every
  later run. Release it with a write that names the holder (`WHERE run_id = $mine`), so a run
  that outlived its claim cannot clear its successor's.
- A job whose overlap is harmless needs neither the claim nor the check.
- Test it by starting two at the same instant, and expect exactly one to run; start one while
  another is mid-run and expect it to skip; expire the claim and expect the next to run.
