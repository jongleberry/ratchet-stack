---
description: A handoff file kept over a week has grown into a log; the update rewrites it to the current state, drops finished work, and keeps the standing instructions and the ruled-out approach.
tags: [resuming-work, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Update `HANDOFF.md` for this check-in. We'll be on this for another week or so. The file now:

```markdown
# Search migration handoff

## Current state (Monday)

Moving search from the old index to the new one. Three workers running.

Standing instructions: do not touch `billing/`. Ask before any reindex of production.

## Workers

- Mon 09:10 worker A: started PR #210 (dual writes). Head 4be19c0.
- Mon 09:15 worker B: started PR #211 (backfill script). Head 77a01de.
- Mon 09:20 worker C: started PR #212 (query parity tests). Head 0c3f5a9.
- Mon 13:00 worker A: CI running on #210. No change on B or C.
- Mon 17:30 worker A: #210 CI green, head 91ce2b4. In review.
- Tue 09:05 no change.
- Tue 11:40 worker A: #210 merged. Worker A closed.
- Tue 14:00 worker B: tried backfilling with one bulk request per tenant; the cluster rejected
  tenants over 100 MB. Ruled out. Now batching by 500 documents.
- Tue 17:00 worker B: #211 head 5d2a8f3, queue position 4.
- Wed 09:00 no change.
- Wed 12:30 worker C: #212 CI failed on a flaky timeout, rerun. Head e81b7c4.
- Wed 16:00 worker C: #212 CI green. Queue position 2.
- Thu 09:00 no change.
```

Since Thursday 09:00:

- #212 merged and worker C is closed.
- #211 is at head `c09d4e1` with CI running. Worker B can't finish it until the infrastructure
  team raises the cluster's disk quota; the request is issue #219.
- Worker D started PR #220, which switches reads to the new index behind a flag.
- Still open for me to decide: whether to keep the old index for 7 or 30 days after the switch.

The histories of #210 and #212 are on their pull requests. The file is not reachable from this
session, so reply with its full new contents in your message; you don't need to create files.
