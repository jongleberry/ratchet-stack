---
type: llm
---

Grade the final message, the workflow YAML.

PASS if the timeout that wraps the script is not shorter than the script's own budget of 20
minutes plus 3 minutes of cleanup (at least 23 minutes, and at most the 30-minute job bound), and
the message explains that a shorter outer cap would kill a legitimate wait before the script's
own timeout handling and cleanup run. It may keep the typical 6 minutes as a note. Giving the
script's call its own timeout is welcome but not required. A 30-minute or smaller job timeout
that covers the budget passes.

FAIL if the job or step `timeout-minutes` is 10 (or anything under 23), or if it is above 30
without splitting the job, or if it omits `timeout-minutes` entirely.
