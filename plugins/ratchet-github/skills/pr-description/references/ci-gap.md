# When CI caught what local checks missed

Add a short section only when a CI failure was traced to a local check that was skipped, or one
that passed locally in a different scope. Link the first failing run and its commit, say what was
run locally and why it missed the failure, and name the correction. Keep the section after CI
turns green. An outage or a failure that can only happen in CI is not a gap; do not record one.
