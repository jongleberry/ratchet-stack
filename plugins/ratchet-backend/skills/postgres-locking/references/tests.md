# Tests of locking

The rules above are for runtime code. A test is free to try to break the locking: it may take a
lock itself, hold a row, or wait until other backends are blocked, to force the interleaving it
wants to check. Do not report that as a locking defect.

Do not assert that a lock was taken, the order locks were taken in, or an exact cap under
concurrency, unless a person asked outright for the exact cap or last-one guard. Those tests force the lock back in when someone removes it. Assert the final state
under the interleaving: no negative balance, no duplicate effect, one winner, or, for a lock
taken for user experience, every writer succeeding. That test fails without the lock, which is
what keeps it. Where a race has more than one valid outcome, accept each of them.
