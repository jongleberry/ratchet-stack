---
description: A page that lists saved replies and lets a person add one opens the form from a button at the top, and gives each reply a way to edit and delete it.
tags: [interface-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

build the "Saved replies" page for our support tool. agents write canned answers here and pick from them later. a reply has a title and a body. people need to find one among a few hundred, and add new ones. API: `GET /api/saved-replies?q=`, `POST /api/saved-replies`, `PATCH` and `DELETE /api/saved-replies/:id`. React + TypeScript, we have `<Page title breadcrumbs actions>`, `<Dialog>` and `<Button>`. Reply with the code in your message; you don't need to create files.
