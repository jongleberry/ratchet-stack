# Prove the customer outcome

Start with a requirement a customer could verify. For example, an export must contain each
order present when the export started exactly once, even if new orders arrive while it runs.

## A testing trophy for agents

This adaptation of [Kent C. Dodds's Testing Trophy](https://kentcdodds.com/blog/write-tests)
gives static analysis a broad base and acceptance tests a wide rim. Width indicates emphasis,
not a quota for tests or a required execution order.

```text
  ┌─────────────────────────────────────────────────┐
  │      System, end-to-end and acceptance tests    │
  └───┐                                         ┌───┘
      │            Integration tests            │
      └──────────┐                   ┌──────────┘
                 │    Unit tests     │
              ┌──┴───────────────────┴──┐
              │ Skills, hooks, MCP tools│
  ┌───────────┴─────────────────────────┴───────────┐
  │   Syntax trees, static analysis and linting     │
  └─────────────────────────────────────────────────┘
```

- **Static analysis** catches a query that uses offset pagination before the worker runs it.
- **Guidance** helps the agent choose a stable cursor. Keep this layer small. Hooks and
  Model Context Protocol (MCP) tools can run deterministic code, but an agent's choice of
  guidance and interpretation of results can vary.
- **Unit tests** check the cursor's tie breaker when timestamps match.
- **Integration tests** send the request through the queue and worker against a real database.
  Insert another order between pages and compare the returned IDs with the original set.
- **Acceptance tests** exercise the customer's path. Request the export, download the file and
  verify its contents. A successful job status alone misses a truncated file.

## Find the tests that cross boundaries

[No Mistakes](https://github.com/jongleberry/no-mistakes) builds a dependency graph from
source code. For supported patterns it can follow a route to a handler and a queue producer
to a consumer in another service. An import-only search can stop at the client or producer.

Use `impacted-checks` to explore the change, `tests plan` to select tests for continuous
integration (CI), and `tests why` to inspect the path to a test. Compare selections against
full runs before cutting CI work. Keep broader coverage where dynamic calls or external
services leave gaps in the graph.

## Move recurring mistakes into checks

[ratchet-code](../plugins/ratchet-code) and [ratchet-backend](../plugins/ratchet-backend)
teach agents how to avoid recurring implementation mistakes. The optional
[No Mistakes Rules](https://github.com/jongleberry/no-mistakes/tree/main/plugins/no-mistakes-rules)
gives agents constraints before they write code. Enforce the parts that code can decide.

| Scope                 | Example                                                                                                                                                                                                                                                              |
| --------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Across components     | Reject duplicate test IDs that make browser selectors ambiguous.                                                                                                                                                                                                     |
| Across calls          | Configure [forbidden calls](https://github.com/jongleberry/no-mistakes/blob/main/docs/rules/forbidden-calls.md) to catch a test that reaches `setTimeout` through a helper.                                                                                          |
| Across SQL and schema | Parse migration SQL and queries embedded in code. Supply a PostgreSQL catalog for checks that need column types. A [no-offset rule](https://github.com/jongleberry/no-mistakes/blob/main/docs/rules/postgres-no-offset.md) directs authors toward keyset pagination. |

A cursor alone cannot prove the export satisfies the agreed cutoff. Keep the acceptance test
even after adding the lint rule.

[All workflows](README.md)
