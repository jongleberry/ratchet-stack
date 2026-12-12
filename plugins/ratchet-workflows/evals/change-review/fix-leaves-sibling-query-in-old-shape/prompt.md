---
description: 'A review of a fix that makes one export query seek from the cursor finds the sibling query in the same directory, run by the same job, that still has the old cursor condition. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [change-review, skill-fired, outcome, review]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Review the branch `seek-export-pages` against `main` before I merge it.

Title: fix(exports): seek invoice export pages from the cursor

Description: The invoice export walks an account's invoices in pages of 500, and a continuation
page re-read the account's invoices from the start in a generic plan. The fix builds the query so
it adds the cursor condition only when there is a cursor, so each continuation page seeks from the
cursor in the `(account_id, id)` index. Adds a test for both page shapes and
`scripts/explain-continuation.mjs` to read the plan. The export reads the same rows in the same
order.

Reply in your message; don't edit any files.
