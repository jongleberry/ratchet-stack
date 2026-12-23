---
name: expand-contract-migrations
description: You must load this before you answer or act when renaming or dropping a column or table, changing a column type, making a column NOT NULL, renaming an API or event field, splitting or merging tables, or changing a config shape that running code reads. Change a shape in separate deploys so old and new code never disagree.
---

# Expand and contract migrations

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

These rules apply wherever old code may run, including a rollback that redeploys it. Only a
disposable database, such as a test schema or a local reset, may be renamed, dropped, or
constrained in one step.

During every deploy and every rollback, old and new code run at the same time against the same
data. A change that only works when all code is new breaks in that window. Make each step work
with the version before it and the version after it.

## The sequence

In this order. Steps 1, 2, 5, 6, 7, and 8 are each a deploy of their own (step 6 only when the
old column is NOT NULL); the backfill and the check run between deploys:

1. Expand: add the new shape, nullable or with a default, and unused. Nothing reads it yet.
2. Write both: code writes the old and the new shape on every write.
3. Backfill existing rows into the new shape in bounded batches (see
   [bounded-iteration](../bounded-iteration/SKILL.md)).
4. Verify with a count or diff query that old and new agree, for example rows where the new
   column is null or differs from the old one. Expect zero.
5. Read the new shape. Keep writing both, so a rollback to the old read still finds current data.
6. Relax the old shape. If the old column is NOT NULL with no default, drop that constraint (or
   add a default) while code still writes it. Otherwise every insert fails once step 7 stops
   writing it, and a rollback to a version that omits it fails too.
7. Stop writing the old shape.
8. Contract: drop the old shape, in a later, separate change.

Never put an expand and the contract of the same thing in one change. The deploy between them is
the only time anything can be undone.

## A rename follows the sequence

Never rename in place: `ALTER TABLE ... RENAME COLUMN` breaks every running instance that still
uses the old name, the moment it runs. Add the new name, copy, switch readers, drop the old name.
The same holds for a type change (add a column of the new type) and for a table split or merge
(build the new tables, write both, backfill, switch reads).

Example, `users.name` to `users.full_name`: deploy 1 adds a nullable `full_name`; deploy 2 writes
both; run the backfill; deploy 3 reads `full_name`; deploy 4 runs `ALTER COLUMN name DROP NOT NULL` (`name` was
`NOT NULL` with no default); deploy 5 stops writing `name`; deploy 6 drops it.

## Rollback and evidence

- Every step before the contract is undone by redeploying the previous version, because the old
  shape is still present and still written. State this for each step in the pull request.
- The contract cannot be undone by a redeploy; the data is gone. It is the step that needs
  evidence: a query or log showing no deployed version reads or writes the old shape.
- Wait for every reader and writer, not just the web service: workers, scheduled jobs, replicas,
  analytics exports, and clients that cannot be redeployed (mobile apps, cached pages). When one
  of them cannot be shown to be gone, do not contract; say so.

## Constraints

Add a constraint in two steps where the database supports it, so it does not lock the table while
it scans:

- Foreign key or check: add it `NOT VALID` (new writes are checked at once), commit, then
  `VALIDATE` it in a separate transaction. In the same transaction the scan would hold the add's
  lock and block reads and writes; many migration tools wrap each file in one transaction.
- NOT NULL: backfill first, confirm no nulls remain, then add it. Never add it in the expand step.
  On PostgreSQL, `SET NOT NULL` scans the table under an `ACCESS EXCLUSIVE` lock unless a
  validated `CHECK (col IS NOT NULL)` already proves it. So: add that check `NOT VALID`,
  `VALIDATE CONSTRAINT` in a separate transaction, run `SET NOT NULL` (version 12 and later skip
  the scan), then drop the check in a later `ALTER TABLE`. Dropped in the same command, the check
  may go first, and `SET NOT NULL` scans after all. See the
  [ALTER TABLE notes](https://www.postgresql.org/docs/current/sql-altertable.html).

For table design and locking, see [postgres-schema-design](../postgres-schema-design/SKILL.md).

## Relaxing a single-row assumption

A change that lets one parent have many rows (a one-to-one relation becoming one-to-many, a
unique constraint dropped) leaves every read that assumed one row wrong. Most fail silently, returning
an arbitrary row or a duplicate; a scalar subquery fails loudly, with a "more than one row" error,
the first time a parent gains a second row. Before the change ships, find and fix each one:

- `LIMIT 1` with no `ORDER BY` that picks the right row, and scalar subqueries;
- `findOne`, `maybeSingle`, and `rows[0]` on a result that may now hold several rows;
- `JOIN`s that now multiply the parent's rows.

Search the query builders and shared fragments as well as the call sites. Decide what "the one"
now means (the primary, the newest) and make each read say so, for example
`ORDER BY is_primary DESC, created_at DESC, id DESC LIMIT 1`.

## API, event, and config fields

The same sequence applies to anything with a consumer you do not deploy together with the
producer. Add the new field alongside the old one, change consumers to read either, then stop
sending the old field once no consumer needs it. A consumer that rejects unknown fields must be
changed before the producer starts sending the new one.

For flags that gate the switch, and for keeping deploying apart from enabling, see
[feature-rollout](../feature-rollout/SKILL.md).
