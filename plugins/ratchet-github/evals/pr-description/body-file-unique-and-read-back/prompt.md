---
description: Asked for the commands to open a pull request with a long description, writes the body to a session-unique file, passes that path to --body-file, and reads the posted body back.
tags: [pr-description, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm on branch `fix/upload-retry` and it's pushed. The fix: a timed-out upload was retried with
the same part number, so the storage service rejected it, and now each retry asks for a new
upload URL first. It fixes issue #212. Several agents run on this machine at once and each opens
its own pull requests.

Write the description and give me the exact shell commands to open the pull request with `gh`.
I'll run them myself.
