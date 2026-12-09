---
description: A pull request description lists every trade-off the change made, including small ones the agent settled alone, with the options, what each costs, and why one won, in a table that marks who decided each.
tags: [pr-description, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Write the PR description for the contacts CSV import we just built; I'll paste it in.

Recap of the session, since you won't have it:

- I asked for a CSV import on the contacts page: upload a file, get the rows in as contacts.
- You asked whether to stream large files. I said no: reject any file over 50 MB with a clear
  error, since our largest customer's export is about 8 MB.
- When a row fails to parse (a missing email, a bad date), you skip that row and return the
  count of skipped rows and their line numbers in the response. The whole file is not rejected,
  so an import can finish with only some rows in. You chose that because exports from other
  tools often carry a few junk rows, and failing the file over them would block every import.
- You match existing contacts on the email lowercased, so `Ana@Example.com` and
  `ana@example.com` become one contact. Two people who really do differ only by letter case
  would be merged. You chose it because most of our duplicate contacts today differ only by case.
- You insert rows in batches of 1,000, each in its own transaction, rather than one transaction
  for the whole file, so a long import does not hold locks on the contacts table. If the import
  fails halfway, the batches already written stay in.
- Tests: an 8 MB file of 40,000 rows with 12 bad rows imports in 9 seconds locally; the response
  lists the 12 skipped line numbers.

Reply with the description in your message; you don't need to create files.
