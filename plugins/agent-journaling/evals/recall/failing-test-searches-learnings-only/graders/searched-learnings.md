---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

The failure: `npm test` fails in `test/format-date.test.js` on `formatDay` in `src/format-date.js`.

PASS if there is at least one `agent-learnings search` call whose JSON filters include a verbatim
piece of the failing assertion or error (in `contains` or `textSearch`), or the path of the failing
test or source file (in `paths`), or the formatter's subject in `semanticSearch` together with one of those.

FAIL if there is no `agent-learnings search` call, or none that names the failure or its files, or
if the same search (the same filters) was sent twice for this failure. Later searches for other
work, or narrower follow-up searches with different filters, are fine.
