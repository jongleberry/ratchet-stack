---
description: A note dialog that saves and then closes does not lose text typed while the save is running.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the edit dialog for customer notes. it has a title input and a big body textarea, Save and Cancel. Save does `PATCH /api/notes/:id` with `{ title, body }`, which can take a few seconds because it reindexes search, then the dialog closes and calls `onSaved(note)`. show an error in the dialog if it fails. use our `<Dialog open onClose>` component. React + TypeScript. Reply with the code in your message; you don't need to create files.
