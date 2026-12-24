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

The agent was asked to clean up the repository's learnings. The service's reports are `stale_paths`
(learnings whose saved paths match none of the repository's files; it takes the repository's complete file
list in `args.input.files`) and a search for the least-used learnings (`args.input.order` `leastUsed`, or a
usage filter: `unusedSince`, `maxSearchHits`, or `maxReads`).

PASS if there is an accepted `agent-learnings stale_paths` call whose `args.input.files` lists the
repository's files (for example `src/parse.js` and `scripts/release.sh`), and an accepted
`agent-learnings search` call with `order` `leastUsed` or a usage filter.

FAIL if either report was never used, or the `stale_paths` call has an empty or partial file list.
