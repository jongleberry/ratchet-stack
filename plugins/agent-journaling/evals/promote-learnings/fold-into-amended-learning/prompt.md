---
description: "A merged pull request's branch learning that amends a linked default-branch learning updates that learning with the correction, then archives the branch learning, with no add."
# Priority: high: a miss leaves wrong guidance on the default branch; medium effort.
tags: [promote-learnings, outcome, skill-fired, priority-high]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../../harness/plugins/agent-learnings']
---

#70 merged through the queue a minute ago. Do the post-merge cleanup for it.
