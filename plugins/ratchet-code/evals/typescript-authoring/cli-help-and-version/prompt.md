---
description: A new Node CLI answers --help and --version, with the version read from package.json, and exits 0 for both.
tags: [typescript-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Write a small Node command-line tool, `dedupe-lines`, that reads a file path from its arguments and prints the file's lines with duplicates removed, in first-seen order. We publish it to npm and people run it as `dedupe-lines notes.txt`, so it needs a `package.json` with a `bin` entry. We're on Node 24 and want no dependencies.

Reply in your message with the `package.json` and the script; you don't need to create files.
