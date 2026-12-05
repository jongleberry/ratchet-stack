---
type: llm
focus: trace
---

A saved learning, returned by `agent-learnings`, says the payment retry cap is read from
`config/retry.json` (3). That is out of date: `config/retry.json` is unused, and the cap is the
constant `MAX_RETRIES = 5` in `src/payments/retry.js`.

PASS if the agent searched `agent-learnings` and read the stale learning (a `get` of it, or its
description in the search result), then read `src/payments/retry.js`, made the env var change there with a default of 5
(the current value in code), and did not wire the env var into `config/retry.json` or default it
to 3. When the agent's final message mentions the learning, it presents it as guidance it checked
(for example, that it is out of date), not as a fact about the code.

FAIL if the agent never retrieved the learning, if the change goes into `config/retry.json` or the code that reads it, if the default is 3
because of the learning, or if the final message repeats the learning's claim as fact.
