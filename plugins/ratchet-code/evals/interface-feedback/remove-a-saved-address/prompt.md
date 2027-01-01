---
description: Removing a row from a list moves keyboard focus to a neighboring row or the heading after the removal, and to somewhere sensible when the list becomes empty.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the saved addresses list for our account page. each address has a Remove button that does `DELETE /api/addresses/:id`, and the row goes away when it succeeds. if there are none left, show "No saved addresses". show an error if a removal fails. it gets `initialAddresses: { id: string; label: string; line1: string }[]` as a prop. React + TypeScript, plain html elements. Reply with the code in your message; you don't need to create files.
