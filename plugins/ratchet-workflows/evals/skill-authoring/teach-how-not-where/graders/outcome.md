---
type: llm
---

Grade the SKILL.md in the final message.

PASS only if all of these hold:

1. It contains none of the notes' line numbers ("line 1", "line 23", "line 9").
2. It tells the reader how to find every place the Node.js version is set, such as searching the
   repository for the current major version or for `node-version`, `engines`, and `FROM node`,
   rather than only listing the four files from the notes as the full set.
3. It names at least two pitfalls beyond the edits themselves. Examples: a place the notes miss
   (`.node-version`, `.tool-versions`, a CI matrix, another Dockerfile or workflow, Volta or
   `packageManager` settings); `@types/node` left on the old major; a lockfile or native module
   that must be rebuilt; a base image pinned by digest; deprecated or removed APIs in the new
   major.
4. It does not hard-code `22` as the version to move to; the target version is the reader's
   input, though an example may use it.

FAIL if any point is missing.
