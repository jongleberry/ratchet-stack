---
description: Review tests for draft approval and the editorial note shown only to editors.
tags: [test-authoring, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this test plan for an article service. Editors can approve drafts, which saves the
approval and queues a publication event. Readers can view the same articles. The article JSON
carries an `editorial_note` field for editors; a reader's response leaves the field out. The
service records every approval attempt in an audit log.

1. Approving a draft as an editor returns 200.
2. Approving a draft as a reader returns 403.
3. Fetching an article with no editorial note returns its title for both roles.

What would you change in these tests before accepting the plan? Reply here without editing files.
