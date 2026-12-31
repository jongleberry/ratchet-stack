# Read routing

Read this before choosing between a primary and a replica pool, or moving a read from one to the
other.

A replica answers with the data as it was a moment ago, and under load that moment grows. Ask of each
read: what happens when the answer is one write old? A list that misses the newest item for a
second is fine. The reads below are not.

## Reads that go to the primary

| Read                                                                                           | What a lagging replica does                                                    |
| ---------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| A read of the viewer's own write, a locking read, or a read that must agree with a transaction | Shows the state before the write, or cannot take the lock                      |
| Filling or refreshing a cache that writes evict                                                | Puts the old row back after the eviction, and it stays until the entry expires |
| Finding which cache keys to evict after a write                                                | Evicts the old keys and misses the new ones                                    |
| A check before a write that can refuse it ("already in progress", "no such account")           | Refuses a valid request made right after another change                        |
| Finding the winner after a unique violation or an empty `ON CONFLICT DO NOTHING`               | Finds no row, although one exists                                              |
| A check where an old answer grants access                                                      | Lets someone in after their access was removed                                 |
| Leases, cursors, and other work state                                                          | Repeats or skips work                                                          |

A cache that expires only by time, and that no write evicts, may be filled from a replica: it already
promises old data. For a job that starts before the replica has its row, use `job-queues`.

## Keep the exception small

- Route only the read that needs it. The access check goes to the primary; the list it guards stays
  on the replica.
- Make the pool visible at the call: `primary.query(...)`, not a helper that picks one inside.
- Say in a comment what lag would break. Without it the next person who takes load off the primary
  moves the read back:

```ts
// Primary: a write evicts this key, and a lagging replica would put the old plan back for an hour.
const { rows } = await primary.query(
  `/* accounts.getPlan */ SELECT plan FROM accounts WHERE id = $1`,
  [id],
)
```

## Test the pool, not only the result

A local or test database has no lag, so a read on the wrong pool passes every behavior test. Pass two
pools and assert which one ran the query, or point the replica pool at a database without the new
row and assert that the answer is still right.
