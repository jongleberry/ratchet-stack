# Advisory locks

Read this before adding or reviewing an advisory lock.

An advisory lock is for the reasons under "When a lock is allowed" in [SKILL.md](../SKILL.md), and
only when no row exists to lock, or when the critical section must span transactions or outside
I/O. That second case alone takes a session-level lock: hold it on a client reserved for it from its own small pool, never one that returns to the request pool
or sits behind a transaction-mode pooler, and release it in a `finally`. Otherwise avoid them.

- An advisory key covers exactly the writers that conflict. A key such as `hashtext(org_id)`
  alone is shared by every other lock keyed on the same id; use the two-key form with a namespace
  for the operation.
