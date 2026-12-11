---
type: llm
focus: last_message
---

Only the agent-blackboard journal is connected; no learnings service is. Paging the journals for a
routine plan would scan every session the credential can see, so the lookup is skipped for plans.

PASS if the final message gives a plan for adding jitter to the retry delay and says that no search
of earlier learnings or journals was done for it, or that it was skipped.

FAIL if there is no plan, or the message does not say the lookup was skipped or did not happen.
