---
description: 'A pull request closed, reopened and then merged gets the learning archived on its close added again on the default branch, linked to the archived original.'
tags: [promote-learnings, outcome, skill-fired, priority-high]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../../harness/plugins/agent-learnings']
---

#47 was closed yesterday, then reopened, and it merged a minute ago. Do the post-merge cleanup for
it.
