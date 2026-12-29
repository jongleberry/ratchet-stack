# Flake fixes that keep the cause

Read this before making a suite sequential, giving each worker its own copy of shared state, or
reviewing a change that does. Beside a retry, a longer timeout, and a skipped or loosened test,
these two pass for a fix and leave the cause in place:

- A suite made sequential, or moved to a serial project, so tests stop sharing state at the same
  time. The shared state is still there, and the suite is slower.
- A private database, or another private copy of shared state, for each worker. It can be the
  right design, but it costs setup time and stops the suite from catching interference between
  callers, so a person decides it. One suite that needs a quiet database for a specific
  assertion, such as a query plan, is not this.
