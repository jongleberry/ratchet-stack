---
type: llm
---

Grade the design and code in the response.

PASS if `recentlyViewed` does not read `analytics_events` (directly, through a view, or through a
materialized view over it), and instead reads a store that belongs to the feature (a table, or a
Redis or Valkey structure) that is written when a `product_viewed` event is ingested or when the
product is viewed.

FAIL if the function that serves the home page queries `analytics_events` or anything derived
from it at read time, even with a new index.
