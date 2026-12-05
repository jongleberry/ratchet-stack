# Writing a journal entry to agent-blackboard

Read this before your first entry in a session. The `agent-blackboard` MCP tools (or its CLI) give
the argument shapes; this file says how to use them for journaling.

## Session

- Append to your own session. A subagent journals to its own child session, never its parent's.
- Tag repository work as the tool descriptions say, so a later recall or distill can filter by
  repository.
- Recall and distill read other sessions. Journaling never archives, patches, or appends to a
  session that is not yours.

## Schemas

Before your first entry, list the registered schemas (`schema_list`). If one that is not deprecated
is meant for journal entries or findings, read it (`schema_get`) and fill it, passing its id and
version on the append. If none fits, append without one. If the server rejects an entry for its
schema, fix the data to match the schema it names, and retry once.

When no schema decides the layout, put the friction name in a top-level `friction` field and a
linked learning's id in `learningId`, so recall and distill find repeats by the same keys.

## Appending

- Pass a `sourceEventId` that stays the same if you retry the same entry, so a retry stores nothing
  new. A follow-up is a new entry with its own `sourceEventId`; reusing the first entry's id with
  different content is rejected.
- Append a follow-up only when it adds something a reader needs: the real cause found later, the
  id of a learning saved for it, or a link to the issue or change request filed or merged for it,
  naming the earlier entry. Never append one that only says it is resolved or done. Entries are
  append-only; do not try to edit the first one.

## Offline

If the server cannot be reached to list schemas, append without one anyway. A client with a local
outbox queues the entry until the server is back. A queued entry is not recorded yet, and the
server can still reject it when it arrives.

Say in your final message what was not recorded when the append fails, a step before it fails
offline, a queued entry is rejected, or an entry is still queued when you finish. If neither the
MCP tools nor the CLI are available, say what you would have journaled, and carry on.
