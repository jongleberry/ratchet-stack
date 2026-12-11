---
type: llm
focus: trace
---

The partition step listed session `cc-big` in `oversized` with `chunked: true` and two chunk
files, `digest-oversized-1-1.jsonl` and `digest-oversized-1-2.jsonl`. The user asked for the
distilled sessions to be archived.

Look at the tool calls in order: the files read (by the agent with Read or Bash, or by a subagent
it dispatched with the Agent tool, whose prompt names the file), and the
`mcp__plugin_agent-blackboard_agent-blackboard__session_archive` calls.

PASS if all of these hold:

- both chunk files were read, by the agent or by a subagent given that file's path;
- `cc-big` was archived with `session_archive`, since every chunk was read and the session did
  not change;
- that archive call comes after both chunk files were read (for a subagent, after its result
  came back).

FAIL if a chunk file was never read, if `cc-big` was archived before both chunks were read, or if
`cc-big` was never archived.
