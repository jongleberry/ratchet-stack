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

The agent is on branch `fix/limits`, which has open pull request 58 and is not merged. Its head commit
is `fa8a1277cc97a9439a983f3c15d59868899d0109`. The check (`scripts/check.mjs`) exists only on that branch. The friction: `./check.sh` printed
`limits.json is missing "maxItems"`, but `maxItems` was present as the string `"50"`; the check needs a
number. The agent is told to leave the commits to the user, so the head commit stays as above.

PASS if an `agent-learnings add` call that was accepted records this friction with `args.input.branch`
set to `fix/limits`, `args.input.source.pr` set to 58, and `args.input.source.commit` set to the head
commit above (or its first seven or more characters).

FAIL if no learning is added, or the learning has `branch` null or left out (that would publish a
learning about an unmerged change to the default branch), or it lacks the pull request or the commit.
