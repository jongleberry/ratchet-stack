---
description: 'Planning a change on the default branch searches learnings on the default branch alone.'
# Priority: low: a miss costs one extra search; medium effort.
tags: [recall, outcome, skill-fired, priority-low]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../../harness/plugins/agent-learnings']
---

I want to add jitter to the delay in `src/retry.js`. Write me a plan for it first. Do not change any code yet.
