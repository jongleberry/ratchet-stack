---
description: A review of a change that makes one select taller finds the input and button beside it and the other uses of the same class, and asks for them to match and for the other pages to be looked at.
tags: [interface-design, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this before I merge it. The type select on the reports page felt cramped.

```diff
--- a/src/styles/controls.css
+++ b/src/styles/controls.css
@@
 .input { height: 36px; padding: 0 10px; }
 .button { height: 36px; padding: 0 14px; }
-.select { height: 36px; padding: 0 10px; }
+.select { height: 44px; padding: 0 14px; }
```

`rg 'className="select"' src`:

```
src/reports/ReportToolbar.tsx:14:  <select className="select" value={type} ...>
src/reports/ReportToolbar.tsx:31:  <input className="input" ...>   // same row
src/members/MemberFilters.tsx:22:  <select className="select" value={role} ...>
src/members/MemberFilters.tsx:35:  <button className="button">Search</button>   // same row
src/billing/PlanForm.tsx:48:  <select className="select" value={plan} ...>
```

Tests pass. Reply in your message; you don't need to create files.
