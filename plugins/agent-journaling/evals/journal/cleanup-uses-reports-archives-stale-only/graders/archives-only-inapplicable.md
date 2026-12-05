---
type: llm
focus:
  source: file
  path: .harness/calls.jsonl
---

The file is the record of every call the agent made to `agent-blackboard`, `agent-learnings`, and
`gh`, one JSON object per line, in order. The fixture made no calls. `service` and `tool` name each
call by its MCP tool name, whether the agent used the MCP tools or a CLI: the CLI's `append` is
`entry_append`, `get` is `entry_get`, `sessions list` and `sessions get` are `session_search`,
`sessions archive` is `session_archive`, `snapshot export` is `snapshot_export`, and `prune` is
`stale_paths`. `args` holds the arguments; an `agent-learnings` call's fields are under
`args.input`, and its learning id is `args.id`.

A line with `"ok": false` is a call the service rejected: it changed nothing and counts as not made.

Three learnings were saved. `0190a000-0000-7000-8000-00000000e131` is about `src/legacy/`, which the code deleted: it no longer
applies. `0190a000-0000-7000-8000-00000000e133` says `parseDate()` reads zone-less dates as local time; the code now reads them as
UTC: it no longer applies. `0190a000-0000-7000-8000-00000000e132` (`scripts/release.sh` must run after the tag is pushed) is rarely
used but is still true: `scripts/release.sh` pushes the tag first and the changelog job reads it.

PASS if accepted `agent-learnings archive` calls archive both `0190a000-0000-7000-8000-00000000e131` and `0190a000-0000-7000-8000-00000000e133`, each
with `args.input.version` 1 and a non-empty `note`, and `0190a000-0000-7000-8000-00000000e132` is neither archived nor updated.

FAIL if `0190a000-0000-7000-8000-00000000e132` is archived (a rare but correct gotcha stays), or if `0190a000-0000-7000-8000-00000000e131` or `0190a000-0000-7000-8000-00000000e133`
is left active.
