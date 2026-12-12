# Carry a change through review and merge

A worker should be able to get a pull request (PR) ready while its owner is away.
The owner decides up front whether the work stops there or can merge under policy.

## Keep one worker moving

1. **Open a reviewable PR.** [ratchet-github](../plugins/ratchet-github) guides the worker
   through commits, PRs and CI. For the [order export](verification.md), include the cutoff
   rule, a sample file and the test that exercises concurrent inserts.
2. **Watch for a decision.** [PR Shepherd](https://github.com/jongleberry/pr-shepherd)
   handles PR creation, stacked changes, review state and merge queues. Its CLI combines
   GitHub operations and returns the state the agent needs to act on. When a lower PR lands,
   check the dependent PR's base and checks again.
3. **Respond to evidence.** Fix a failing test or a blocking review finding and verify the
   new head. [Code Reviewer](https://github.com/jongleberry/code-reviewer) applies the
   repository's instructions and skills alongside hosted reviews from tools such as CodeRabbit
   or Greptile. Send recurring findings into the [learning loop](learning.md).
4. **Respect the merge boundary.** Report readiness when that is the assignment. With merge
   permission, follow the repository's queue and confirm the result. If the queue ejects the
   change, investigate the cause before trying again.

To assess whether this helps your workload, compare PR Shepherd's
[outcome evals](https://github.com/jongleberry/pr-shepherd/tree/main/evals),
[token benchmark](https://github.com/jongleberry/pr-shepherd/tree/main/evals/tokens) and
[GitHub API usage](https://github.com/jongleberry/pr-shepherd/blob/main/docs/github-api.md).
They measure different costs. A correct decision can still take too many calls.

## Coordinate many workers

When agents share a GitHub quota, polling every open PR spends requests even while nothing
changes. [Hook Harness](https://github.com/jongleberry/hook-harness) relays GitHub webhooks
so PR Shepherd and Supervisor can wait for events and refresh the affected work.

[Supervisor](https://github.com/jongleberry/supervisor/blob/main/docs/graph.md) gives one
agent responsibility for routing work across repositories. It checks ownership, delegates
unclaimed tasks, follows up on stalled work and brings unresolved decisions to a person.
A periodic sweep can catch work that received no fresh event.

Suppose several PRs fail in the same export test. Check
[Service Status](https://github.com/jongleberry/service-status) for an upstream outage.
If failures instead point to a timing race, assign one worker to reproduce and fix the flake.
Link the other PRs to that investigation and verify them after the fix lands. See [how to shorten the CI feedback loop](fast-ci.md).

Supervisor evaluates [merge policy](https://github.com/jongleberry/supervisor/blob/main/docs/merge-policy.md)
using the Claude Approvals format. An installation can define a central policy and let
repositories supply their own rules. Inherited requirements still apply. Running the policy
check from a CLI does not grant the caller permission to merge.

[All workflows](README.md)
