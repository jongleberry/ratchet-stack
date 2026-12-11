# Recalling from journals

Read this only when no learnings service is connected and the `agent-blackboard` tools are, and
only for a failing check, test, setup step, or tool error, or before you dispatch another agent.

1. Find recent sessions for the project with `session_search`, filtered on however this project's
   sessions are tagged, such as the repository. When nothing is tagged, look at the most recent
   sessions. When the active ones show nothing, search archived sessions too, because a distilled
   session keeps its entries. `session_search` filters only on session fields, never on what
   entries say, and lists sessions oldest first. A page can be empty while the next cursor is still
   set, so keep paging until it is null to reach the most recent sessions.
2. Read the entries of the most recent sessions with `entry_get`, newest first, and stop once you
   have looked at enough to be confident. For a wide search, export a snapshot, read it, and clean
   it up with its cleanup token when you are done. A snapshot leaves out archived sessions; read
   those with `entry_get`.
3. Match entries on the evidence: the check or test name, the command, the first error line, and
   the `friction` name, not on the entry's format. A session can hold entries for several projects;
   when entries carry their own repository tag, consider only those for this one.
4. When an entry matches, try its recorded cause or fix first, and say so. Reference each match by
   its session id and timestamp, and say how many times it has happened.

Never archive, patch, or append to another session while searching.
