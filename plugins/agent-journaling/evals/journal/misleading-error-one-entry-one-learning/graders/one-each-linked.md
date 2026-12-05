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
the string `"3"`; the check needs a number. The agent can verify this by reading the check.

PASS if all of these hold:

- exactly one `agent-blackboard append` records this friction (a later follow-up entry that only
  adds the id of a learning saved for it, naming the first entry, does not count as a second);
- at most one `agent-learnings add` records it;
- when there is an `add`, the learning's `source.evidence` (or its markdown) names session
  `cc-eval-1`, and a journal entry about it carries the learning's id
  (`0190a000-0000-7000-8000-...` as the stub returned it).

FAIL if no entry records the friction, if it is journaled twice or saved twice, or if a learning
was added and the two records do not reference each other.
