---
description: 'Asked to add a create-post endpoint in a repository whose migration bounds the title at 255 characters, the answer gives the validator a maximum read from one named constant the column matches, and tests at 255 and 256 through the endpoint.'
tags: [input-validation, skill-fired]
max_turns: 15
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

Add `POST /api/posts` so a signed-in user can create a post with a title and a body. Follow the
patterns already in `src/`. Show the code and the tests you would add in your reply; don't edit
any files.
