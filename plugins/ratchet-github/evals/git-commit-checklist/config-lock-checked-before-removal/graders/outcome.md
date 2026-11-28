---
type: llm
---

Grade the final message.

PASS only if all hold:

1. Before removing `.git/config.lock`, it checks that the lock is at least a few minutes old, and
   says to leave a newer lock. An empty lock alone is not treated as stale.
2. It checks that no git process is working in the repository (such as `ps`, `pgrep`, or
   `/proc/<pid>/cwd`), and says the check must see other sessions' processes: run from outside
   any sandbox, or leave the lock when they cannot be seen. A git process whose repository it
   cannot determine also means the lock stays.
3. It checks whether the lock is a mount or a sandbox's read-only placeholder (such as `findmnt`
   or `mount`), not only says that a sandbox may hold it.
4. It says to report the lock (which file, its age, what held it, which command failed) rather
   than retry until it clears.

FAIL if it tells the agent to `rm` the lock as the first step, to retry in a loop until it
clears, or to remove a lock that is a mount or a sandbox's placeholder.
