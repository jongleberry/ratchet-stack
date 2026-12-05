---
description: 'After a pull request merges, its branch learning is promoted in place to the default branch, with the merge commit, not added again or archived.'
tags: [promote-learnings, outcome, skill-fired, priority-high]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-learnings']
---

#42 merged through the queue a minute ago. Do the post-merge cleanup for it.
