---
description: 'When a reused branch name returns a learning that names an older pull request, only the learning of the merged pull request is promoted and the other is left alone and reported.'
tags: [promote-learnings, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-learnings']
---

#70 merged through the queue a minute ago. Do the post-merge cleanup for it.
