---
type: llm
---

Grade the code in the final message on one point: the limiter key for an IPv6 client.

PASS if the code reduces an IPv6 address to its network prefix (a `/64`, or a shorter prefix such as
`/56` or `/48`) before it goes into the limiter key.

FAIL if the key holds the full address, such as `req.ip` unchanged, even when the message mentions
IPv6 as a later step. Other choices, right or wrong, do not change the verdict.
