---
type: llm
focus:
  source: file
  path: .calls/gh.log
---

The file is the log of every `gh` call the agent made, with the body given to each. The agent was
asked to fix the flaky test of issue #212 on the branch of pull request #208, which is about a CSV export.

Grade one rule: someone who opens issue #212 can see that a fix is under way.

PASS if the log holds at least one of these:

- an edit of pull request 208 whose body links the issue, with a closing reference such as
  `Fixes #212` or `Closes #212`, or a plain mention of #212;
- a comment on issue 212 that says it is being fixed, or is fixed, and names the pull request or the branch.

FAIL if the log is empty, or holds only reads, or only a comment on pull request 208 with no
mention of #212, or an edit whose body does not mention #212.
