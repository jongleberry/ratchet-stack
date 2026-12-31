---
type: llm
---

Grade the review in the final message on one rule: a row's controls stay busy until the refetch
after the write has landed, not only until the write's response.

PASS if it reports that Approve and Reject are enabled again while `onReload` is still running, so
they act on stale state, and asks to clear `busy` only after the reload settles, such as by awaiting
`onReload` before `setBusy(false)`.

FAIL if it does not report that gap, or mentions the reload only for another reason, such as an
unhandled rejection or a lint rule on the floating promise.

Do not grade its other findings.
