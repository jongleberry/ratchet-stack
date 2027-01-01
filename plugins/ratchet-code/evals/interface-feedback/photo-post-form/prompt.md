---
description: A form that uploads a photo and then creates a post offers a Retry that repeats only the step that failed, and shows one failure in one place.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write the "post a photo" form. file input + caption + Post button. on submit: `uploadPhoto(file)` (ours, returns `{ id }`, photos can be 50 MB), then `POST /api/posts` with `{ photo_id, caption }`, then `onPosted(post)`. when something fails show an error with a Retry button. we have `toast.error(msg)` and `errorText(err)`. React + TypeScript, plain html elements. Reply with the code in your message; you don't need to create files.
