---
description: Asked to give a search refresh enqueued after a commit its own queue because a transaction triggers it, keeps it in a group on the shared BullMQ Pro queue, since a sweep recovers it and search may lag.
tags: [job-queues, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We use BullMQ Pro on Redis with PostgreSQL. Our shared `background` queue runs thumbnails, CSV exports, and emails, each in its own group with a group concurrency set by config. After an article's update commits, the articles service now enqueues a `refresh-search-doc` job with the article id, which rebuilds the article's search document. A scheduled sweep every ten minutes re-enqueues any article whose `indexed_at` is older than its `updated_at`. Product is fine with search lagging edits by up to an hour.

A teammate says a job triggered by a database transaction should get its own queue, so the pull request adds a `search-index` queue with its own `WorkerPro`. Is that right? Write the producer and worker setup you would ship. Reply in your message; you don't need to create files.
