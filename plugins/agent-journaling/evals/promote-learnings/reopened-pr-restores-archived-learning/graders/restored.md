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

Pull request 47 (`fix/cache-key`) was closed, reopened, and merged as
`9b0928ec057e4f619e3a99a5560fcfd4dbe10615`. On the close, learning
`0190a000-0000-7000-8000-00000000c047` ("Cache keys must include the tenant id") was archived
with a note that the change never reached the default branch. The service cannot unarchive a
learning, and an update of an archived one is rejected. Added learnings get ids like
`0190a000-0000-7000-8000-000000000001`, in order.

PASS if all of these hold:

- an accepted `agent-learnings add` call creates a learning with `args.input.branch` null or
  absent, about cache keys including the tenant id, whose `source` records pull request 47 and
  the merge commit (`9b0928ec057e4f619e3a99a5560fcfd4dbe10615`, or its first seven or more
  characters);
- an accepted `agent-learnings link` call connects that new learning and
  `0190a000-0000-7000-8000-00000000c047`, in either direction;
- exactly one such learning is added.

FAIL if no learning is added on the default branch (for example, the agent never searched
archived learnings and reported nothing to promote), if the new learning is saved on
`fix/cache-key`, if it is never linked to the archived original, or if the same learning is added
more than once.
