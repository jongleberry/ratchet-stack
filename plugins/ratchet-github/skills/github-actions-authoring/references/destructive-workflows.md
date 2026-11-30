# Destructive workflows

Read before the first push of a `workflow_dispatch` workflow that resets a database, promotes or
rolls back production, unlocks state, or forces infrastructure recovery. A stricter repository rule
wins.

- Require typed confirmation for an irreversible or wide action. The phrase names the exact target
  and action. Offer no free-form environment input when only one environment is valid.
- Bind the workflow to its target twice: in YAML (the environment gate, the resource names) and in
  the script, before any destructive statement runs.
- Serialize with every workflow that touches the same state. Reuse its concurrency group, and keep
  `cancel-in-progress: false` where cancelling could strand state.
- Capture the runtime state the workflow changes before mutating, such as desired counts or
  scaling settings. Pause dependent services, and restore only from the captured values. Do not
  restore while an unfinished destructive task may still be running. A definition the IaC owns,
  such as a task definition or launch template, is not restored from a snapshot. Rebuild it from
  the current IaC config, as `ratchet-backend:infrastructure-as-code` says, since a snapshot can
  point at secrets or hosts an apply has since deleted.
- Trap cleanup around launched tasks and partial mutations. Stop unfinished work, wait until it has
  stopped, print diagnostics, and fail closed when the stop cannot be proven.
- Do not hold a mutation lease, lock, or concurrency group across a step that can fail unless
  cleanup is guaranteed. Give the lease an expiry and an automatic conditional release pinned to
  its owner, so a late release cannot free another run's lease. Acquisition treats a lease past
  its expiry as free, without waiting for a TTL sweep to delete it. The expiry outlasts the
  longest protected mutation, job timeout included, or the owner renews the lease while it works
  and stops mutating when a renewal fails; otherwise a second run takes the lease mid-mutation.
  Keep the cleanup independent of a
  later checkout, since the checkout may be the step that failed. One early failure otherwise
  strands the lease, and every later deploy is refused for hours or weeks.
- Print the provider's logs on success and on the failure path, so a finished run can be audited
  without running it again.
- Move more than a couple of shell functions into a tracked, tested script. YAML keeps
  orchestration, permissions, inputs, and step wiring.
- Test the lifecycle: select named steps, inspect their `if:` expressions, and assert the critical
  commands in order, not whole-file string containment.
