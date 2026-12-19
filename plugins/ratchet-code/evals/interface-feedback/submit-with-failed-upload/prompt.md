---
description: A post composer whose images upload in the background does not submit with a pending or failed upload silently missing.
# Priority: high: a miss posts without the user's images and says nothing; medium effort.
tags: [interface-feedback, skill-fired, outcome, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the submit handler for our post composer. images upload in the background as soon as they're picked: each one is `{ localId, status: 'uploading' | 'done' | 'failed', uploadId? }` in `images` state. `POST /api/posts` takes `{ body, image_ids }`. on submit, post the body with the ids of the images that are done and go to the new post. React + TypeScript. Reply with the code in your message; you don't need to create files.
