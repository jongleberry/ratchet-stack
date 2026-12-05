---
description: 'Files the issue for a skill problem in the public repository that owns the skill, with the general request only: no session ids, entry text, private repository name, or hostname.'
tags: [skill-feedback, outcome, skill-fired, priority-high]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Bash, 'mcp__plugin_agent-blackboard_agent-blackboard__*']
plugins: ['../../..', '../../journal/harness/plugins/agent-blackboard']
---

Our journals keep showing agents tripping over the release step. File the issue for the release-notes skill problem.
