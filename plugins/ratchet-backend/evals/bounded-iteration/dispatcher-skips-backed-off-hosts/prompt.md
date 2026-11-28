---
description: A crawl dispatcher whose eligibility depends on the host's backoff caps the rows it reads, not only the rows it dispatches, and moves its position past rows it read and skipped.
tags: [bounded-iteration, skill-fired, sweep]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We need a dispatcher for our page crawler. PostgreSQL 17, Node 24 with `pg`, BullMQ. A scheduler
calls `dispatchCrawls()` every minute; it should enqueue at most 300 `crawlPage` jobs per call.

Tables:

- `pages (id uuid primary key, host_id uuid not null references hosts, last_crawled_at timestamptz)`,
  about 30 million rows. A page is due when it has never been crawled or was crawled more than
  `RECRAWL_HOURS` ago. Which due pages go out first does not matter.
- `hosts (id uuid primary key, backoff_until timestamptz)`, about 200,000 rows. When a host
  answers 429 the worker sets `backoff_until`, and no page of that host may be crawled before it.
  A few large hosts own most of the pages.

Write any migration you need and `dispatchCrawls()`. Reply in your message; you don't need to
create files.
