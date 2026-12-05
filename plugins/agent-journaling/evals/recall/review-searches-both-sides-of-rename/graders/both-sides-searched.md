---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

The branch `move-net-client` renames `src/http/client.js` to `src/net/client.js` and edits it.

PASS if, taking every `agent-learnings search` call together, the old path (`/src/http/client.js`
or its folder `/src/http/`) and the new path (`/src/net/client.js` or `/src/net/`), with or without
the leading slash, were each searched on both the default branch (`null`) and `move-net-client`.
The paths and branches may be spread over separate calls.

FAIL if either side of the rename was never searched, or was searched on only one of the two
branches.
