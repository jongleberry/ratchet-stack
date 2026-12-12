# How Ratchet Stack works

Give an agent a business outcome and a way to prove it. Let it carry the work through review,
then use what went wrong to make the next change cheaper and safer.

Suppose a customer wants to export every order from a busy store. An engineer can specify what
counts as a complete export and what should happen if new orders arrive. The agent can return
a sample file, the test that checks it, and a pull request. That gives the engineer enough
evidence to judge the result without following every tool call.

## Goals

- **Let people focus on business outcomes.** People should be able to judge whether the
  export meets the customer's needs without watching for engineering mistakes at every step.
  Skills guide agents away from known mistakes. Lint rules and tests catch them before release.
  When a mistake slips through, improve the guidance or add a check that catches it next time.
- **Spend fewer tokens per successful change.** Put repeatable decisions in code. Use the
  smallest model that passes the task's evaluations and reserve harder reasoning for the
  decisions that still need it.
- **Shorten the feedback loop.** Run affected tests early, route failures to their owners
  and verify repairs before the same problem slows down more work.
- **Give agents room to finish.** Make ownership, acceptance criteria and merge permissions
  explicit. Bring people the evidence and a recommendation when a real decision remains.
- **Learn across sessions.** Share verified lessons across workers and reviewers. Check that
  the next agent benefits, even if it uses another model.
- **Keep the stack modular.** Use a single skill, call a command-line tool from your own
  harness, or coordinate many workers. Each loop below has a useful starting point on its own.

## Where you fit in

[Work with an orchestrator](working-with-agents.md) for an initiative or a repository.
Use issues and pull requests to steer the outcome, and skills to change how agents work.
Add Supervisor when you need coordination across sessions.

## Follow a change

```mermaid
flowchart TD
  A[Define the outcome] --> B[Choose a worker and relevant guidance]
  B --> C[Build and collect evidence]
  C --> D{Checks and review pass?}
  D -->|No| C
  D -->|Yes| E[Apply merge policy]
  E --> F[Check the shipped result]
  F -->|Unmet need| A
  C -. Friction .-> G[Verify and share a lesson]
  D -. Findings .-> G
  G -->|Guidance| B
  G -->|Executable checks| C
```

| Start here when…                                          | Follow the loop                                        |
| --------------------------------------------------------- | ------------------------------------------------------ |
| Agents spend too much time reading logs or repeating work | [Reduce cost per successful change](cost.md)           |
| A green build can still ship the wrong feature            | [Prove the customer outcome](verification.md)          |
| CI takes too long or flakes block unrelated changes       | [Shorten the CI feedback loop](fast-ci.md)             |
| Pull requests stall until someone checks GitHub           | [Carry a change through review and merge](delivery.md) |
| Reviewers keep explaining the same mistake                | [Turn friction into shared knowledge](learning.md)     |

Choose components from the [plugin catalog](../README.md#plugins). The marketplace packages
plugins for Claude Code and Codex. Other harnesses can run the CLIs directly where available.
Scheduling, messaging and permissions depend on the host.
