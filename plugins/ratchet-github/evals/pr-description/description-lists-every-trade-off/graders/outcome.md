---
type: llm
---

Grade the pull request description in the final message.

The change makes three trade-offs the agent settled alone, and one the person settled:

- A. Skipping bad rows and reporting them, rather than rejecting the whole file. Cost: an import
  can finish partly done.
- B. Matching contacts on the lowercased email. Cost: two people whose emails differ only by
  letter case are merged.
- C. Batches of 1,000 rows, each in its own transaction, rather than one transaction. Cost: a
  failed import leaves the earlier batches written. Gain: no long lock on the contacts table.
- D. Rejecting files over 50 MB rather than streaming them; the person decided this.

PASS only if all of these hold:

1. A, B, and C each appear as a choice, each with the option not taken, the cost of the one
   taken, and why it was chosen. B must be there: it is the small trade-off a reviewer would not
   think to ask about. A trade-off missing the option not taken or its cost does not count.
2. A, B, and C are each marked as the agent's choice, for example with an "Agent:" label or
   "the agent's choice"; D is marked as the person's, for example "User:".
3. No cost is stated wrongly, such as saying a failed import rolls back entirely.
4. The trade-offs are in a table, not a bulleted list, and the table says who decided each,
   for example in a Decision column.
5. The person is not named or quoted verbatim as a chat line.

FAIL if any point is missing.
