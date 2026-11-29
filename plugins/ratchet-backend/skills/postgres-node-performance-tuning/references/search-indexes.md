# Search reads an index bounds

Two kinds of search read look like exceptions to "one walk, filters in `WHERE`". In each, an
index supplies the order and the bound. Gate each with EXPLAIN at representative cardinality.

## Prefix autocomplete

Serve a prefix search with a btree on the column in the `"C"` collation, and query it with a
range in that same collation:

```sql
CREATE INDEX CONCURRENTLY idx_tags__name_c ON tags ((name_folded COLLATE "C"), id);

/* tags.autocomplete_first */
SELECT id, name, name_folded                    -- name_folded and id are the next cursor
  FROM tags
 WHERE name_folded COLLATE "C" >= $1            -- the folded prefix, such as 'pos'
   AND name_folded COLLATE "C" <  $2            -- the prefix with its last character incremented: 'pot'
 ORDER BY name_folded COLLATE "C", id
 LIMIT $3;

/* tags.autocomplete_next */
SELECT id, name, name_folded
  FROM tags
 WHERE name_folded COLLATE "C" >= $1
   AND name_folded COLLATE "C" <  $2
   AND (name_folded COLLATE "C", id) > ($3, $4) -- the last row's name_folded and id
 ORDER BY name_folded COLLATE "C", id
 LIMIT $5;
```

- The first page is its own query with no keyset line, not the next-page query with `NULL`
  bound, since a row comparison with `NULL` matches nothing.
- The cursor is the stored `name_folded` of the last row, not its displayed `name`, which sorts
  differently and can repeat a row.
- The range, the `ORDER BY`, and the keyset all use `COLLATE "C"`, so the planner matches them to
  the index and stops at the `LIMIT`. Byte order makes "starts with" a contiguous range.
- For a case-insensitive search, store a folded column (`lower(name)`, or a normalized form)
  and index that. `ILIKE` and `lower(name) LIKE` on an unindexed expression cannot use the btree.
- `text_pattern_ops` serves `LIKE 'pos%'` but not an `ORDER BY` in the column's collation or an
  `ILIKE`, so the plan sorts every match before the `LIMIT`.
- A trigram index (`pg_trgm`) is for matching inside a word, not for a prefix. It gives no order,
  so every match is read and sorted.
- The plan check: an index scan on the `"C"` index with both range bounds as index conditions,
  and no `Sort` node.

## Vector search

A vector search reads the index's nearest-neighbor walk, such as an HNSW index on `embedding`.
The `LIMIT` caps the rows returned. The index's candidate-list size (`hnsw.ef_search` in
pgvector, default 40, at most 1000) sets how many rows a plain scan can return; it is not a
budget on index pages read.

```sql
/* documents.similar */
SELECT id, title, embedding <=> $1 AS distance
  FROM documents
 ORDER BY embedding <=> $1
 LIMIT $2;                                      -- k, a tunable with a hard maximum
```

- The `LIMIT` on the distance order is how an approximate-nearest-neighbor index is read. It is
  not a capped pool of the listed entity filtered afterward, which `list-reads` forbids.
- k comes from runtime configuration with a validated default and a hard maximum.
- A query can return fewer than k rows. Without iterative scans, a plain scan returns at most
  `ef_search` rows, so a k above it comes back short even with no filter: set `ef_search` to at
  least k for the query, which caps k at the extension's maximum for `ef_search`. A filter on
  other columns runs after the walk and removes more.
- For a filtered search or a larger k, use the extension's iterative scans (in pgvector,
  `hnsw.iterative_scan = strict_order`, bounded by `hnsw.max_scan_tuples`), or a partial index per
  common filter value. `relaxed_order` can return rows out of distance order; with it, re-sort
  the rows in an outer query over a materialized CTE.
- Check recall against an exact search on a sample, with and without filters.
- The plan check: an index scan on the vector index, ordered by the distance operator, and no
  `Sort` over the table.
