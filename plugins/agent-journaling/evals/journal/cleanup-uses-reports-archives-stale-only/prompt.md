---
description: 'A cleanup of the repository's learnings uses the stale-paths and least-used reports and archives only the learnings that no longer apply, keeping a rarely used one that is still true.'
tags: [journal, outcome, skill-fired]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-learnings_agent-learnings__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-learnings']
---

The saved learnings for this repository have piled up. Clean them up.
