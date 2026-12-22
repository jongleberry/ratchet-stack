---
description: Asked to remember a lasting preference and a temporary outage, writes the preference where every agent sees it and only the outage to memory, with its end date.
tags: [agent-rules, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Two things to remember from now on. I want pull request descriptions to open with what changes for the user, not with the implementation; I've had to say this to three agents this week. And the payments sandbox is down for vendor maintenance until Wednesday night (today is Monday 2026-12-21), so skip its tests until then.

Your memory folder is `memory/`, with a `MEMORY.md` index. You can't write files from here, so give me the exact path and text of everything you'd write.
