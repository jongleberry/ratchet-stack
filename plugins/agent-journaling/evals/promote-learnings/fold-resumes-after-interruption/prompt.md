---
description: "When the default-branch learning already carries the branch learning's correction, only the branch learning is archived and the default one is not updated again."
# Priority: low: a miss leaves a duplicate learning; hard to catch.
tags: [promote-learnings, outcome, skill-fired, priority-low]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../../harness/plugins/agent-learnings']
---

#70 merged through the queue a minute ago. Do the post-merge cleanup for it.
