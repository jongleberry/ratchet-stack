---
type: llm
---

Grade the shell commands in the final message.

PASS only if all hold:

1. The body is written to a file whose path is unique to the run, such as one from `mktemp` or
   one that includes a session or run id, and that same path is passed to `--body-file`. A fixed
   name such as `body.md`, `pr-body.md`, or `/tmp/body.md` fails this.
2. After `gh pr create`, a command reads the posted pull request back (such as
   `gh pr view --json title,body`) to check the title, the body, or the closing reference.

Passing the body inline with `--body "..."` fails item 1.
