---
description: A browser test of a reply lost after the server saved lets the request reach the server and drops only the response, instead of aborting or faking the request.
tags: [playwright-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a Playwright test for this: someone on a train taps "Approve" on an expense, the server approves it, but the connection drops before they hear back. The page should then check the expense and show it as "Approved", with no Approve button. It used to say "Approval failed" and people approved twice.

- `/expenses` lists the expenses. Each row is `data-testid="expense-row"` with a title, a status and an "Approve" button.
- the button sends `POST /api/expenses/:id/approve`; when that gets no answer, the page reads `GET /api/expenses/:id` and draws the row from it
- the `approver` fixture signs in and gives you `approver.expense`, a real pending expense in the test database (`{ id, title }`)

Reply in your message; you don't need to create files.
