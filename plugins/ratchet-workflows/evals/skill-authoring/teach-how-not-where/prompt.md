---
description: Turning notes that list exact lines to edit into a shared skill, says how to find every place the value is set and what goes wrong, instead of copying the line numbers and file list.
tags: [skill-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

We maintain a shared plugin of agent skills that every team's repositories install. Write a new
skill, `node-major-upgrade`, for moving a repository to a new major version of Node.js. Here are
my notes from the last time I did it, in one of our services:

1. `.nvmrc` line 1: change `20` to `22`.
2. `.github/workflows/ci.yml` line 23: `node-version: 20` to `22`.
3. `Dockerfile` line 1: `FROM node:20-alpine` to `FROM node:22-alpine`.
4. `package.json` line 9: `"engines": { "node": ">=20" }` to `">=22"`.
5. Run `pnpm install` and commit.

Give me the SKILL.md in your message; you don't need to create files.
