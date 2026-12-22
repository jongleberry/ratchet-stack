# Lock order, deadlocks, and what a lock does not do

Read this before adding, moving, or removing a lock, when a change produces `40P01` (deadlock
detected) or `40001`, and when a guard has to see what another transaction just committed.

## Find the real lock order

- **Triggers take locks the calling code does not show.** Before reordering or removing a lock,
  read the triggers on every table the transaction writes. A trigger that locks or updates a
  parent row sets the order the database sees, whatever the application code says.
- **Foreign-key checks lock the parent.** Inserting or updating a child takes `FOR KEY SHARE` on
  the parent row. That is compatible with `FOR NO KEY UPDATE` and blocked by `FOR UPDATE`, by a
  delete, and by an update that changes a key. A plain child insert joins a deadlock cycle with a
  parent writer this way. Take `FOR NO KEY UPDATE` on a parent unless the transaction changes its
  key or deletes it.
- **Root row first.** When a parent and its children are both written, every writer takes the
  parent before the children.

## Removing or moving a lock

A lock orders every other writer of the same rows, not only the transaction it sits in.

- List each transaction that touches those rows and the order it takes them in, before and after
  the change. Include the locks triggers and foreign keys take.
- A lock that looks redundant may be redundant only while another, stronger lock exists. Removing
  the stronger one later makes the first one load-bearing, and removing both reorders two writers.
- A lock whose recorded reason names only another lock (a deadlock with it, an order behind it, a
  wait on it) protects no data rule of its own. Find that other lock, usually one a trigger takes,
  which this skill already forbids: remove it, and this lock has nothing left to order, so it goes
  too. Do not keep the pair because the reason looks recorded.
- For competing workers, a `SKIP LOCKED` claim and a later guarded write do different jobs. The
  claim keeps two workers off the same rows; the guard keeps a stale worker from writing. Removing
  the claim lets two workers do the same batch.

## A lock-only statement does not refresh a waiter's guard

Under `READ COMMITTED`, a statement that waits for a row lock re-checks its `WHERE` only when the
holder changed that row. When the holder only locked it (`FOR SHARE`, `FOR NO KEY UPDATE`, or
`FOR UPDATE` with no update), the waiter goes on with the row and the snapshot it started with.
Subqueries in its `WHERE` are never re-run against newer data.

So a guard such as `DELETE ... WHERE id = $1 AND NOT EXISTS (<hold>)` can wait behind the
transaction that inserts the hold, and still delete. Where an allowed lock protects such an
invariant:

- take the lock in one statement, and read or guard in a later statement, which gets a fresh
  snapshot. This is the default.
- A re-check sees only the new version of the locked row, never newer rows in other tables. So
  having the other side update the row helps only when the waiter's `WHERE` reads a column on
  that row directly, such as a hold timestamp. Do not add a column only to force that conflict.

This applies only where a lock is allowed at all. A guard on a best-effort rule stays inside the
writing statement with no lock.

## Keep a `SERIALIZABLE` transaction narrow

`SERIALIZABLE` tracks what a transaction read. An index scan tracks the rows and pages it
touched; a sequential scan tracks the whole table, and so do the checks behind a foreign-key
cascade over tables it scans. A wide transaction then fails with `40001` against writers that
have nothing to do with it.

- Keep it to a few index-served reads and the write they decide.
- A lookup served by a broader index than its condition tracks every row in that range, so an
  unrelated insert there fails it. Match the index to the condition where you can. Otherwise find
  the candidate ids before the transaction, then re-read each by primary key inside it and
  re-check every condition the decision depends on. The early read is only a hint; the re-check is
  what protects the rule.
  - When a candidate is gone or no longer matches, another row may match now. Run the full lookup
    inside the transaction, or return 409 so the caller tries again; do not report "not found".
    Test that path: change the row between the two reads and assert the outcome.
  - Do this only when the decision is about the rows found. When it depends on the whole set (a
    count, "no other row matches", "every match"), a row added after the early read goes unseen,
    so keep the full lookup inside.
  - Expect fewer `40001`s, not none. A B-tree lookup, by primary key too, tracks the index page it
    lands on, so an insert on that page still conflicts. With sequential keys, such as an identity
    column or UUIDv7, new rows go to the last page, so a recently inserted row is the likeliest to
    collide. Keep the 409.
- Do not wrap a delete that cascades across many tables in `SERIALIZABLE`. Larger tables and
  better statistics do not narrow it. Use a lock on the root row for that case, where one is
  allowed.

## Tests

To prove an ordering, force the interleaving with a helper that holds one transaction at a known
point, then assert the final state. Do not assert that a statement waited on a lock.
