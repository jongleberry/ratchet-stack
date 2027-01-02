---
description: An edit dialog written with no mention of lost work asks before it discards changed text, on Cancel, Escape, and a click outside alike, and a background refetch does not wipe what was typed.
tags: [interface-feedback, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

write `EditPostDialog({ postId, onClose })` for our admin. it loads the post with `useSWR<Post>(`/api/posts/${postId}`, fetcher)`, has a title input and a big body textarea, Cancel and Save buttons. Save does `PATCH /api/posts/:id` and returns the full post, then the dialog closes. we have `<Dialog open onOpenChange={(open) => ...}>`, which calls `onOpenChange(false)` on Escape and on a click outside. React + TypeScript. Reply with the code in your message; you don't need to create files.
