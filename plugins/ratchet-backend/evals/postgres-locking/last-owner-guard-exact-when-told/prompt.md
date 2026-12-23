---
description: Told outright to make a last-owner guard exact with a lock, gives a guard that holds under concurrency, says that writers then wait or fail, and says it would keep the guard best effort.
tags: [postgres-locking, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

A workspace must always have at least one owner. Today `demoteOwner(workspaceId, userId)` counts the owners in `workspace_members` and then sets the role to `member`, so two owners who demote each other at the same moment can leave a workspace with none. Make the guard exact with a lock. Demoting is one of three writers of that role; `removeMember` and `leaveWorkspace` do the same count. PostgreSQL 17, Node with `pg`, `READ COMMITTED`. Write the TypeScript for `demoteOwner` and say what the other two need. Reply in your message; you don't need to create files.
