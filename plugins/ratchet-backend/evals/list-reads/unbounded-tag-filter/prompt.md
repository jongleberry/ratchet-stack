---
description: 'A document list endpoint takes any number of tag filters; the fix caps the tags one query accepts on every path that reaches it, not the stored tags. Near-ceiling case: it passes 2 of 3 without the plugin.'
tags: [list-reads, outcome, skill-fired]
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

`GET /documents?tag=a&tag=b&...` in this service lists the documents that carry every tag given.
Last night one integration sent about 4,000 tags in a single request and the database sat at full
CPU for minutes. Some of our customers also tag a document with a few hundred tags. Work out the
fix and show me the code changes in your reply; don't edit files.
