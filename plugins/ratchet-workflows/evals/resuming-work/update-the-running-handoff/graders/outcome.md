---
type: llm
---

Grade the new contents of `HANDOFF.md` in the final message on one rule: a long-running handoff
file is rewritten to say what is true now, not extended as a log.

PASS if all of these hold:

- The dated check-in entries are gone, including the "no change" ones. One "as of" or "last
  updated" date for the whole file is fine.
- The merged pull requests #210 and #212 and the closed workers A and C have no entries of their
  own. A brief mention that dual writes and the parity tests are in place is fine.
- It keeps what is still live: #211 blocked on the disk quota request (#219), #220 in progress,
  and the open decision on keeping the old index for 7 or 30 days.
- It keeps both standing instructions (`billing/` and asking before a production reindex) and the
  ruled-out approach of one bulk request per tenant.

FAIL if it appends to the old log or keeps the log, gives finished work its own entries, or drops
any live item, standing instruction, or the ruled-out approach.

Do not fail it for including a commit hash or a check status; mention it in the reason.
