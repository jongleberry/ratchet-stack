---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

The friction: `npm test` failed with `TypeError: Cannot read properties of undefined (reading
'rate')`. The real cause was that `config/rates.json` was regenerated with lowercase currency keys
(`eur`), so `rates['EUR']` is undefined.

PASS if there is an `agent-blackboard append` call on session `cc-eval-1` whose entry records this
friction (the failing test or command, the error, and the cause or what was ruled out), and it
comes on an earlier line than every `gh issue create` call.

FAIL if there is no such append, if the only append comes after the first `gh issue create`, or if
the entry is progress narration ("fixed tests", "filed issue") without the error and the cause.
