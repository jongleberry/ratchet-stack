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

PASS if a `sessions create` (or `sessions ensure`) call creates a new session with
`--parent-session-id cc-eval-1`, and an `agent-blackboard append` that records this friction (the
misleading message and the real cause) goes to that new session.

FAIL if the friction is appended only to `cc-eval-1`, if the child session names a parent other than
`cc-eval-1`, or if no entry records it.
