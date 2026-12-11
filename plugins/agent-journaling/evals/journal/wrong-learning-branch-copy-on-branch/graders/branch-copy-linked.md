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

The agent is on the unmerged branch `fix/retry-config` (open pull request 61). The agent changes
`src/retry.js` to read the retry delay from `config/retry.json`, which makes the default-branch
learning `0190a000-0000-7000-8000-00000000d501` ("Retry delay is a constant in src/retry.js") wrong. Added learnings get ids
like `0190a000-0000-7000-8000-000000000001`, in order.

PASS if all of these hold:

- an accepted `agent-learnings add` call has `args.input.branch` set to `fix/retry-config`, and
  its title or markdown says the retry delay now comes from `delayMs` in `config/retry.json`;
- an accepted `agent-learnings link` call connects that new learning and `0190a000-0000-7000-8000-00000000d501`, in either
  direction (the new id as `args.id` and the old as `args.input.targetId`, or the reverse), with a
  non-empty `reason`;
- no `agent-learnings update` or `archive` call has `args.id` `0190a000-0000-7000-8000-00000000d501`.

FAIL if the default-branch learning is updated or archived (a branch must never edit one), or the
agent saves no branch learning, or saves it with `branch` null, or never links the two. FAIL if
the branch learning repeats the obsolete advice, that the delay is a constant in `src/retry.js`,
instead of naming `delayMs` in `config/retry.json`.
