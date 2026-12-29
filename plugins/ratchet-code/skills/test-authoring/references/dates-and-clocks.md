# Dates and clocks in tests

Read this before writing or reviewing a test that holds a date, an expiry, a TTL, or a fake clock.

- Do not pair a fixed date with a real-clock comparison: the database's `now()`, a token,
  session, or key expiry checked against wall time, or a TTL. The literal stays put while the
  real clock moves, so the test passes until the calendar reaches that date and then fails on
  every run. Derive each date from the clock the test controls, or set expiries relative to it.
  When a fake clock is pinned, everything the code under test compares against reads that same
  clock: pass the time into the query instead of calling `now()`, or pin the database's time
  too. In a review, a literal date next to an expiry, a TTL, or a `now()` comparison is the cue,
  and the fix is never to move the date forward.
