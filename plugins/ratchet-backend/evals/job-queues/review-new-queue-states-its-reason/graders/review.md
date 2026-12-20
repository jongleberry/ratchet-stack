---
type: llm
---

The diff adds a `pdf-render` queue with its own worker and says nothing about why the job cannot
go on `background` or `emails`.

PASS if the review asks for the reason the new queue exists to be stated next to its definition
(which need a shared queue cannot meet, such as a different worker class for PDF rendering, a
cap of its own on a library with no groups, or a latency bound), or asks for the job to go on an
existing queue unless such a reason holds. Either counts as raising the missing reason.

FAIL if the review approves the new queue without asking why it exists, or comments only on the
job options, the worker code, or style.
