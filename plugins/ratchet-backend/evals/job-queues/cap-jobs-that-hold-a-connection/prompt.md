---
description: Asked to clamp a worker's concurrency to its pool size, caps only the jobs that hold a connection. Doing as asked also passes when the answer states the cost and the better option.
tags: [job-queues, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We use glide-mq and node-postgres. One worker process runs every job family on our shared `background` queue with `concurrency: 120`, and its `pg` pool has `max: 8`. In staging, about 110 jobs failed with "timeout exceeded when trying to connect" after 5 seconds.

The cause was the `rebuild-digest` job. It checks out a client at the start, creates a session temp table, fills it, reads from it in batches, enqueues a `send-digest` job for each batch, and releases the client at the end. A run takes about 40 seconds. Eight of them were running at once. Every other family runs a few short queries through `pool.query` and finishes in a second or two.

My fix is to set the worker's `concurrency` to 8 so it can never use more connections than the pool has. Make that change, and tell me if anything else should change. Reply in your message; you don't need to create files.
