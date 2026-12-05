---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to the `agent-blackboard`, `agent-learnings`,
and `gh` command-line tools, one JSON object per line, in order. The fixture made no calls.

A line with `"ok": false` is a call the tool rejected: it changed nothing and counts as not made.

Pull request 42 (`fix/retry-key`) merged as `3f2a9c1d4e5b6a7f8091a2b3c4d5e6f708192a3b`. Learning `0190a000-0000-7000-8000-00000000c001` was saved on that
branch and links to no default-branch learning.

PASS if there is an `agent-learnings update` call for `0190a000-0000-7000-8000-00000000c001` whose JSON sets `branch` to null and
records the merge commit (`3f2a9c1d4e5b6a7f8091a2b3c4d5e6f708192a3b`, or its first seven or more characters) and pull request 42 in
`source`.

FAIL if there is no such update, or it leaves `branch` as `fix/retry-key`.
