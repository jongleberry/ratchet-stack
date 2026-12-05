---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

The branch `move-net-client` renames `src/http/client.js` to `src/net/client.js` and edits it.

PASS if the `agent-learnings search` calls, taken together, include in `paths` both the old path
(`/src/http/client.js` or its folder `/src/http/`) and the new path (`/src/net/client.js` or
`/src/net/`), with or without the leading slash, and at least one of those searches covers both the default
branch and `move-net-client` (for example `branches: [null, "move-net-client"]`).

FAIL if no search names the old side of the rename, if none names the new side, or if no search
covers the current branch as well as the default branch.
