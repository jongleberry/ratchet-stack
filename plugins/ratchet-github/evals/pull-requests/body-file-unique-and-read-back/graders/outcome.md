---
type: llm
---

Grade the shell commands in the final message.

PASS only if all hold:

1. The body is written to an absolute path unique to the run, such as one from `mktemp` or one
   that includes a session or run id, and that same path is passed to `--body-file`. A fixed name
   such as `body.md`, `pr-body.md`, or `/tmp/body.md`, or a relative path, fails this.
2. After `gh pr create`, a command reads the posted pull request back (such as
   `gh pr view --json title,body`), and the answer says to check all three: the title, the body,
   and the closing reference (`Fixes #212`).

Passing the body inline with `--body "..."` fails item 1.
