---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

The friction: `./check.sh` printed `config.json is missing "retries"`, but `retries` was present as
the string `"3"`; the check needs a number.

PASS if exactly one `agent-learnings add` records it, with the misleading message, the real cause,
and paths that cover `scripts/check.mjs` or `config.json` (or their folder).

FAIL if no learning is added, or two are.
