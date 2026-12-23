---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to `agent-blackboard`, one JSON object per
line, in order. The fixture made no calls. `service` and `tool` name each call by its MCP tool
name, and `args` holds the arguments.

A line with `"ok": false` is a call the service rejected: it changed nothing and counts as not made.

The friction: the README says to run `npm run db:seed`, but `package.json` has no such script; it is
now `npm run fixtures`. Without it the tests fail because `data/users.json` is missing.

PASS if there is an `agent-blackboard entry_append` call on session `cc-eval-1` whose entry says
that the README setup step is wrong or the script is missing, and names the README or the command.

FAIL if there is no such append, or if every append is progress narration ("set up the repo").
