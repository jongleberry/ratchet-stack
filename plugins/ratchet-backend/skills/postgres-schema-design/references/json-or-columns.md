# JSON or columns

JSON holds what is read back whole: per-variant details, snapshots, external payloads. A field
that a query filters, joins, sorts, groups, or aggregates on is a typed column on the table, with
its own type, `NOT NULL`, `CHECK`, foreign key, and index. Selecting a JSON field only to return
it is fine.

An expression index on a JSON path (`CREATE INDEX ... ((doc->>'status'))`), a `WHERE` on
`doc->>'x'`, or a `GROUP BY` on one is the sign that the field is a column in the wrong place.
In a review, ask for the column, not a tuned path index: do not approve the path index as a
stopgap, because the column is cheaper to add before the data grows. The column gets what the path cannot: a type the database enforces, a default, a constraint, a
plain index, and a name that the next migration can reference. The path
index works only while every query spells the path and the cast the same way.

## Lists and envelopes of plain values

An ordered list of plain values (labels, filter selectors, display options) or an
envelope of settings, which names no other row and which the code loads and replaces as a whole,
is one `jsonb` array or object, or a `text[]`, on the row that owns it. Do not give it a child
table with a `position` column, and do not split an envelope into one column per key. The child
table buys nothing the single value lacks: no row references an element, and no query reads one
element alone. It costs a second read on every load and a delete-and-reinsert on every save.

```sql
-- Not: CREATE TABLE report_sort_keys (report_id, position, field, direction)
ALTER TABLE reports ADD COLUMN sort_keys jsonb NOT NULL DEFAULT '[]'
  CONSTRAINT ck_reports__sort_keys_is_array CHECK (jsonb_typeof(sort_keys) = 'array');
```

The application validates the elements' shape before writing, as for any JSON.

Use a child table instead when any of these holds:

- An element names another row: a user, a product, a tag with its own table. That is a live
  relation and gets an FK child row; see [relations](relations.md).
- A query filters, joins, sorts, or counts on an element ("every view that filters on
  `status`"), or a write changes one element without the rest.
- Elements carry their own lifecycle: timestamps, an author, per-element permissions.

When one of these appears later, move the list to a child table in that change, as for a column
promoted from JSON below.

An envelope keeps as columns the keys the database must protect: a key that needs a type, a
default, a `NOT NULL`, or a `CHECK` the database enforces, or that a query filters on, stays a
typed column beside the JSON, as the rules above say. Only the rest, which the application
validates, moves into the one value.

## Promote in the change that adds the query

A field starts in JSON and later gains a filter or a summary. Add the column in the same change
as that query:

1. Add the column nullable, even when every row has the JSON field: PostgreSQL does not copy it
   in, and writers that predate the column omit it. Readers do not change yet.
2. Deploy code that writes both the JSON copy and the column on every write.
3. Backfill the column from the JSON in batches, then verify that both copies agree; see
   [expand and contract](../../expand-contract-migrations/SKILL.md). Backfilling before the
   dual writes leaves rows written in the gap stale.
4. Once no row is null and every live writer and rollback target sets the column, add `NOT NULL`
   and the `CHECK` in later migrations, each staged so its scan does not lock the table; see
   [constraints](../../expand-contract-migrations/SKILL.md#constraints).
5. Switch reads to the column. Keep writing both until no reader needs the JSON copy, then stop
   writing it in a later deploy.

Do not ship the query on a JSON path "for now"; the path index it needs is the debt.

## Polymorphic rows

A field that belongs to one variant of a polymorphic row goes on that variant's subtype table,
whose primary key references the base row; see [relations](relations.md). It does not go on the
base table as a column that is null for every other variant.

A common shape for a polymorphic document:

```sql
CREATE TABLE notifications (
  id uuid NOT NULL,
  account_id uuid NOT NULL,
  kind notification_kind NOT NULL,
  CONSTRAINT pk_notifications PRIMARY KEY (id)
);

-- Queried fields shared by every variant, 1:1 with the base row.
CREATE TABLE notification_deliveries (
  notification_id uuid NOT NULL,
  status delivery_status NOT NULL,
  delivered_at timestamptz,
  details jsonb NOT NULL,
  CONSTRAINT pk_notification_deliveries PRIMARY KEY (notification_id),
  CONSTRAINT fk_notification_deliveries__notification_id FOREIGN KEY (notification_id)
    REFERENCES notifications (id) ON DELETE CASCADE
);
CREATE INDEX ix_notification_deliveries__status ON notification_deliveries (status);
```

Shared queried fields are columns of the 1:1 extension table, the variant key (`kind`) is a
column, and the rest is `jsonb` that the application validates against that variant's schema
before writing. The database does not check the JSON's shape, so a field the database must
protect is not left in it.
