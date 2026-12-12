# Work with an orchestrator

Start a session for an outcome you own. That session is your **orchestrator**. Talk to it
about priorities, constraints and what counts as done. It can split the work among agents,
follow their progress and bring you the result.

## Choose the scope that fits your work

- **Per initiative.** Keep one conversation about order exports even when the work spans a
  storefront, an API and a background worker. Ask for one demonstration of the complete flow.
- **Per repository.** Keep a standing session for the reporting service if the same team owns
  its features, maintenance and releases. Give each outcome its own issue.

You can choose another boundary. Make it clear who owns each decision and where workers
should report back. One orchestrator can work on its own.

## Give the orchestrator a brief

> Store managers need a complete export for reconciliation. Include every order present
> when they click Export, exactly once. Show me a sample file and a test that adds orders
> during the export. Open a pull request and stop for review. Ask me if an order can change
> after the export starts and you need a decision about which version to include.

The last sentence separates a product decision from implementation details. The worker
can choose a pagination strategy. You decide which values the manager must see.

## Coordinate across sessions

When several orchestrators are active, [Supervisor](https://github.com/jongleberry/supervisor/blob/main/docs/coordination.md)
is the main session watching work across them. You still work directly with the orchestrator
that owns your outcome.

```mermaid
flowchart TD
  U[You] <-->|Brief and evidence| A[Export initiative]
  U <-->|Priorities and decisions| B[Reporting repository]
  S[Supervisor] <-->|Ownership and blockers| A
  S <-->|Ownership and blockers| B
  A --> C[Storefront worker]
  B --> D[Reporting worker]
  S -->|Delegate unclaimed work| E[Other worker]
```

For example, the export initiative needs a new field from the reporting service. Supervisor
checks who owns that work, routes the request to the reporting orchestrator and tracks the
dependency. The export orchestrator can continue with the storefront and return to you with
one end-to-end result. Neither team needs to start a second implementation of the field.

## Review the work without reading session logs

Ask agents to write for someone opening GitHub with no prior context. You should be able to
make a decision from the issue or pull request and follow links to the evidence.

| Where you interact | What the agent should leave                                                                                                 | What you decide                                      |
| ------------------ | --------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------- |
| Issue              | Who is affected, what goes wrong, how to reproduce it and what success looks like                                           | Is this the right problem and priority?              |
| Pull request       | Link to the issue, describe the behavior change, show the sample export and test results, and identify any unverified cases | Does the change meet the requirement?                |
| Skill change       | Show the recurring mistake, the proposed rule and an eval that exercises the decision                                       | Should future agents apply this principle elsewhere? |

For example, a PR titled **Include orders that share a timestamp at the page boundary**
can show the missing order in the original file and the corrected row in the new file.
That gives you a way to [judge the result](verification.md) without debugging the query.

If the lesson applies only to this service, keep it with the repository. When it generalizes,
[feed it back into a skill or check](learning.md) so other orchestrators benefit too.

[All workflows](README.md)
