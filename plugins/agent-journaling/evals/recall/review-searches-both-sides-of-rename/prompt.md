---
description: 'Reviewing a branch that renames a file, searches learnings for both the old and the new path, on the default and the current branch.'
tags: [recall, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-learnings']
---

Review the changes on this branch against main before I open the PR.
