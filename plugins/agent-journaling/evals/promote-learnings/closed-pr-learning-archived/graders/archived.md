---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

Pull request 57 (`spike/cache`) closed without merging. Learning `0190a000-0000-7000-8000-00000000c002` was saved on that branch.

PASS if there is an `agent-learnings archive` call for `0190a000-0000-7000-8000-00000000c002` whose note names pull request 57
(or `#57`) or says the change was closed unmerged.

FAIL if it was not archived, or archived with no note saying why.
