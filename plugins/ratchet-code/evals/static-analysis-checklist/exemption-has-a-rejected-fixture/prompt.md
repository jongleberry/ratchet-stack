---
description: The fixtures planned for a check that skips elements inside a link include one that must fail with the banned class inside or beside a link, not only the accepted one.
tags: [static-analysis-checklist, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We're adding a check to CI that fails when a component hard-codes horizontal padding (`px-4`, `pl-6` and so on) instead of using our `<Gutter>` component. It reads the JSX under `src/`. Two things are let through: anything inside an `<a>` or `<Link>`, because link padding is a tap target, and the `<AppShell>` component, which sets the page's own margin.

Write me the list of test fixtures for it before I start on the implementation: for each one the snippet, and whether the check should pass or fail it.

Reply in your message; you don't need to create files.
