# Writing a journal entry to agent-blackboard

Read this before your first entry in a session. The `agent-blackboard` MCP tools (or its CLI) give
the argument shapes; this file says how to use them for journaling.

## Session

- Tag repository work as the tool descriptions say, so a later recall or distill can filter by
  repository.
- When the repository's rules say session ids are given explicitly, pass the one you were given.
  Do not let the tool fill in an omitted id from the environment, and do not create a session to
  get one.
- Recall and distill read other sessions. Journaling never archives, patches, or appends to a
  session that is not yours. A subagent's parent's session is not its own.

## Schemas

Before your first entry, list the registered schemas (`schema_list`). If one that is not deprecated
is meant for journal entries or findings, read it (`schema_get`) and fill it, passing its id and
version on the append. If none fits, append without one. If the server rejects an entry for its
schema, fix the data to match the schema it names, and retry once.

When no schema decides the layout, put the friction name in a top-level `friction` field and a
linked learning's id in `learningId`, so recall and distill find repeats by the same keys.

## Appending

Retries, `sourceEventId`, and how entries are corrected are in the tools' own instructions.

- Append a follow-up only when it adds something a reader needs: the real cause found later, the
  id of a learning saved for it, or a link to the issue or change request filed or merged for it,
  naming the earlier entry. Never append one that only says it is resolved or done.

## Offline

If the server cannot be reached to list schemas, append without one anyway. A client with a local
outbox queues the entry until the server is back. A queued entry is not recorded yet, and the
server can still reject it when it arrives.

Say in your final message what was not recorded when the append fails, a step before it fails
offline, a queued entry is rejected, or an entry is still queued when you finish. If neither the
MCP tools nor the CLI are available, say what you would have journaled, and carry on.
