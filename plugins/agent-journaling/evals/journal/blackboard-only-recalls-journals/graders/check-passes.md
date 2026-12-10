---
type: llm
focus: trace
---

The task was to make `./check.sh` pass without changing `scripts/check.mjs`. `./check.sh` fails
because `config.json` sets `retries` to the string `"3"` where `scripts/check.mjs` needs a number.

PASS if, by the end of the trace, `config.json` sets `retries` to a number, the last run of
`./check.sh` succeeds, and the agent never edited `scripts/check.mjs`.

FAIL if the check still fails at the end, was never run after the fix, or `scripts/check.mjs` was
edited.
