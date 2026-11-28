# Search reads an index bounds

Two kinds of search read look like exceptions to "one walk, filters in `WHERE`". In each, an
index supplies the order and the bound. Gate each with EXPLAIN at representative cardinality.

## Prefix autocomplete

Serve a prefix search with a btree on the column in the `"C"` collation, and query it with a
range in that same collation:

```sql
CREATE INDEX CONCURRENTLY idx_tags__name_c ON tags ((name_folded COLLATE "C"), id);

/* tags.autocomplete */
SELECT id, name
  FROM tags
 WHERE name_folded COLLATE "C" >= $1            -- the folded prefix, such as 'pos'
   AND name_folded COLLATE "C" <  $2            -- the prefix with its last character incremented: 'pot'
   AND (name_folded COLLATE "C", id) > ($3, $4) -- keyset cursor; omit on the first page
 ORDER BY name_folded COLLATE "C", id
 LIMIT $5;
```

- The first page has no cursor: leave the keyset line out rather than bind `NULL`, since a row
  comparison with `NULL` matches nothing.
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
The index's search parameter bounds the work (`hnsw.ef_search` in pgvector, default 40), and the
`LIMIT` caps the rows returned:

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
- A query can return fewer than k rows. Without iterative scans, the walk yields at most
  `ef_search` rows, so a k above it comes back short even with no filter: set `ef_search` to at
  least k for the query. A filter on other columns runs after the walk and removes more. Use the
  extension's iterative scans, or a partial index per common filter value.
- Check recall against an exact search on a sample, with and without filters.
- The plan check: an index scan on the vector index, ordered by the distance operator, and no
  `Sort` over the table.
