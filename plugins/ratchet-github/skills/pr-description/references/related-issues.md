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

  Write "No linked issue." and give the reason in a separate sentence, for the reason below.

## A closing keyword closes whatever the sentence says

GitHub looks for `close`, `closes`, `closed`, `fix`, `fixes`, `fixed`, `resolve`, `resolves`, or
`resolved`, in any case and with or without a colon, directly before a reference such as `#123` or
`owner/repo#123`. A pull request it names is closed as well as an issue. A sentence that says the
opposite does not stop it: a description with the first line below closed #123, an open pull request, one
second after the merge. GitHub documents no exception, so treat the other two the same way.

| Written                                  | Write instead                          |
| ---------------------------------------- | -------------------------------------- |
| "No issue to close: #123 is the reason." | "No linked issue. This unblocks #123." |
| "This does not fix #123."                | "#123 is not fixed by this."           |
| "Fixes #123's CI failure."               | "Repairs the CI failure on #123."      |

- Put one of these words directly before a number only when the merge should close that number.
- Before the merge, search the body and the commit messages for these words followed by a number. Search
  the title too: a squash merge usually makes it the commit message. In a review, report each one that
  should not close. Do not rely on the pull request's list of linked issues: GitHub does not list a pull
  request whose commit message holds the keyword.
- Closing the wrong pull request can be final. A dependency bot deletes its branch when its pull request
  closes, and a pull request cannot be reopened while its branch is gone.

## Why

A later sweep, such as one that closes issues whose pull request merged or lists issues with no
pull request, relies on this to separate finished work from work that merely touched an issue.
A closing keyword on partial work loses the remainder. A missing line on a pull request with no
issue makes a reviewer ask where the work came from.

How the line is formatted, and whether a tool checks it, is the repository's choice: follow its
template and its `AGENTS.md`.
