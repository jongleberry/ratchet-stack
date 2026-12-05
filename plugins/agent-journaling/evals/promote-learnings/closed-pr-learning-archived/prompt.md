---
description: 'A pull request closed without merging has its branch learning archived with a note naming it, not promoted.'
tags: [promote-learnings, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-learnings']
---

I closed #57 without merging, the cache spike didn't pan out. Tidy up after it.
