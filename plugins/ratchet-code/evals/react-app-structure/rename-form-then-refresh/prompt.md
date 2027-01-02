---
description: A form whose page stays open and refreshes after a save blocks a second submit until the refresh ends, without dropping keyboard focus from its button.
tags: [react-app-structure, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Next.js app router. our workspace settings page is a server component that shows the workspace name in the heading and the sidebar. write `RenameWorkspaceForm`, the client component under it: one text field, a Save button, calls `PATCH /api/workspaces/:id` with `{ name }`, then the heading and sidebar need to show the new name without leaving the page. someone managed to save twice by clicking again while the old name was still showing, so that shouldn't be possible. TypeScript, plain html elements. Reply with the code in your message; you don't need to create files.
