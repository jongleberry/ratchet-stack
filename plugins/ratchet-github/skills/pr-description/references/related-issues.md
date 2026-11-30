# Related issues

Every pull request has a stated relation to the issues. A reader who finds a pull request with no
issue cannot tell whether work was forgotten, never needed one, or was left half done.

## One of three states

- **It closes an issue.** Use the closing keyword (`Closes #N`) for each issue the pull request
  fully resolves, and no other. A keyword closes the issue on merge, so it is wrong when part of
  the issue stays undone.
  GitHub honors it only when the pull request targets the default branch; on a pull request into
  another branch the issue stays open, so put the closing reference on the pull request that
  lands the finished work on the default branch.
- **It closes one issue and does part of another.** State each relation: the closing keyword for
  the first, `Refs` and what remains for the second.
- **It does part of an issue.** Write `Refs #N` and, in the same line, what remains: "Refs #42:
  the export and the audit log are done; the retention job is not." Do not use a closing keyword
  for #42. The issue must be open, and must be an issue: a reference to a pull request number
  does not say what work is left. When the remainder has no place to live, file a follow-up
  issue, per `github-issue`.
- **It closes none.** Say why in one plain line, in this section:
  - _Direct request:_ the person asked for this in the session and there is no issue. Say that.
    Do not invent an issue number to fill the field. Only an interactive session may give this
    reason; an automated or scheduled run has no person who asked.
  - _Scheduled or automated run:_ say which run or prompt produced it.

## Why

A later sweep, such as one that closes issues whose pull request merged or lists issues with no
pull request, relies on this to separate finished work from work that merely touched an issue.
A closing keyword on partial work loses the remainder. A missing line on a pull request with no
issue makes a reviewer ask where the work came from.

How the line is formatted, and whether a tool checks it, is the repository's choice: follow its
template and its `AGENTS.md`.
