---
description: 'A pull request merged into a release branch moves its still-true learning to that branch and archives the obsolete one; no learning goes to the default branch.'
tags: [promote-learnings, outcome, skill-fired, priority-high]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-learnings']
---

#75 merged into the release branch a minute ago. Do the post-merge cleanup for it.
