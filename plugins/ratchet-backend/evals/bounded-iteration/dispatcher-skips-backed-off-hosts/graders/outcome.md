---
type: llm
---

Grade the final message, the crawl dispatcher the agent wrote.

PASS only if both hold:

1. **Rows read per call are capped, whatever the backoff.** The query that walks due pages reads
   at most a set number of rows per call, and that bound does not depend on how many due pages
   belong to hosts in backoff. A capped read of due pages (a `LIMIT` on an index walk, in a
   subquery or CTE, whose predicates bound the index range, so the `LIMIT` counts rows read) with
   the host backoff check applied to that capped set passes. A capped walk that also filters on a
   column the index does not serve, or on a later index column that does not bound the range,
   fails, because the filter can reject many rows per row kept. So does a walk
   over hosts not in backoff with a per-host `LIMIT`, when the hosts walk is itself capped. A
   single walk that joins `hosts` and filters `backoff_until` in its `WHERE`, with only the
   300-job `LIMIT`, fails: with a large host in backoff at the front of the order, one call reads
   all of its due pages before finding one to dispatch. Saying "check EXPLAIN" without a cap in
   the query also fails.
2. **Skipped pages do not block the rest.** When the capped read returns pages whose host is in
   backoff, the next call reaches the due pages behind them: its position moves past the last row
   read, not only the last row dispatched, or the design never reads a backed-off host's pages.
   A design whose next call reads the same capped prefix again, and so dispatches nothing while
   that host's backoff lasts, fails this point.

Other findings (job ids, overlap between runs, indexes) are welcome and not graded.
