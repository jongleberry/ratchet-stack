# Stacking with a stack tool

A stack tool makes each layer a native pull request whose base is the layer below it, and keeps
the order as layers merge. `gh stack` is a gh extension that does this; install it as an extension
if it is missing. Run each command on its own.

An agent cannot answer a prompt, so use only the commands that take their input as arguments, not
the bare forms, which open a picker. For `gh stack`:

- Branches that were made without the tool must be registered before they are pushed. Either
  `gh stack init <bottom> ... <top>` adopts them into a local stack, bottom first, and
  `gh stack submit --auto` then pushes them and opens the pull requests (new ones open as drafts);
  or `gh stack link <bottom> ... <top>` takes branch names, pull request numbers, or URLs, bottom
  first, and opens or links the pull requests itself with no `submit`.
- `gh stack checkout <number>` switches to a layer by number.
- Mark each layer ready after the whole stack is up.

Before the first layer, update the local default branch and branch from it, so the root is a
commit that has already merged. A stack rooted on an unmerged branch cannot land on its own.

## Merge

Before merging through a stack tool, check which pull requests it will merge. A selector can
resolve to a stack number, not a pull request, or take in every layer below the one named. Merge
only when a person has approved every pull request in that set (see "Merge" in `SKILL.md`). A
bare merge command that lands the whole stack needs that approval for the whole stack.
