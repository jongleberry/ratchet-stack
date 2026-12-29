---
description: A settings form sends only the fields the person changed, so a rename from an old tab does not undo a newer privacy setting.
# Priority: high: a miss makes a private list public again; the person who renamed it sees nothing wrong.
tags: [interface-feedback, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the settings form for a reading list. fields: name (text), description (textarea), visibility (`'public' | 'private'`), and allow_comments (checkbox). the page passes the loaded list as a `list` prop. Save calls `PATCH /api/lists/:id`; every field in the body is optional. after it saves, show "Saved" and stay on the page. a list can have several owners and they all use this form. React + TypeScript. Reply with the code in your message; you don't need to create files.
