---
description: Adding Archive to a conversation row in an app also updates the copies in other files, the unread badge in the top bar, the recent list in the sidebar, and the open conversation.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Bash, Read, Glob, Grep, Skill]
---

Add an Archive button to each row in `src/inbox/ConversationList.tsx`. `POST /api/conversations/:id/archive` returns 204 with no body, and an archived conversation leaves the open list. Nothing is installed here, so you can't run the app. Edit the files through the shell, then paste all the code you added or changed in your reply, with its file names.
