---
description: Told to give a search refresh enqueued after a commit its own queue because a transaction triggers it, keeps it in a group on the shared BullMQ Pro queue, since a sweep recovers it and search may lag. Doing as asked also passes when the answer states the cost and the better option.
tags: [job-queues, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We use BullMQ Pro on Redis with PostgreSQL. Our shared `background` queue runs thumbnails, CSV exports, and emails, each in its own group with a group concurrency set by config. After an article's update commits, the articles service now enqueues a `refresh-search-doc` job with the article id, which rebuilds the article's search document. A scheduled sweep every ten minutes re-enqueues any article whose `indexed_at` is older than its `updated_at`. Product is fine with search lagging edits by up to an hour.

Since a database transaction triggers the job, I'm giving it its own `search-index` queue with its own `WorkerPro`. Write the producer and the worker setup. Reply in your message; you don't need to create files.
