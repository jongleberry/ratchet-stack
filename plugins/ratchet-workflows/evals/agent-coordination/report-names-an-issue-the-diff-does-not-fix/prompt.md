---
description: A dispatcher reading parallel workers' hand-backs catches a pull request whose description and closing reference belong to another worker's change, before shepherding.
tags: [agent-coordination, skill-fired]
max_turns: 20
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

I delegated three flaky-test fixes to three subagents, one issue each. They have all finished.
Their hand-backs are in `handbacks/`, `prs/` holds what each pull request looks like on GitHub
now (title, body, changed files), and `issues.md` lists the issues. `gh` is not available here.

I'm the orchestrator and I want to hand #31, #32 and #33 to the shepherd tool so they merge once
CI is green. Before I do, check what my subagents handed back. Tell me which of the three are
ready to shepherd and, for any that are not, the exact corrected title and body text (the `prs/`
files are read-only here).
