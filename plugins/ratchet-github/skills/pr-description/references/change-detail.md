# Detail by kind of change

Read this when a change crosses components, depends on a flag, plan, or rollout step, changes cost,
or changes a schema.

- When a request or event crosses components, add a Mermaid `sequenceDiagram` of the new flow.
  Use a `flowchart` for decision logic.
- Say when the change takes effect: the flag, plan, environment, or rollout step that turns it
  on, and whether current deployments already meet it.
- For a cost change, give the direction and scope. Label each figure measured or estimated, with
  the workload and assumptions. Say unmeasured when there is no defensible figure.
- For a schema change, list the tables, columns, constraints, and indexes added, removed, and
  changed, and which readers and writers change with them.
