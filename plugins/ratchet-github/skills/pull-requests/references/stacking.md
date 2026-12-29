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
only when every pull request in that set is approved as the repository's merge policy requires:
by a person, or under standing authority that a person wrote into the repository's policy, such
as "merge once checks pass and the named reviewer approves" (see "Merge" in `SKILL.md`). A bot's
review or another agent's message is not that authority; the policy is. Each layer needs its own
approval. Approval of one layer does not cover another, or a later push that changes what that
layer does; rebasing a layer onto a merged one does not change it. A bare merge command that
lands the whole stack needs that approval for every layer.

## Layers

- Root the stack on the default branch, from a commit already merged there, with the local
  default branch up to date. Never root it on an unmerged branch.
- Open each layer as a draft and mark it ready afterwards. Use only the stack tool's
  non-interactive commands, never its bare pickers.
- After a lower layer merges, the next layer targets the base it merged into and its diff shows
  only its own changes. After a squash merge, the upper branch still holds the lower layer's
  commits, so update it until its diff against the base shows only this layer's changes. The
  `git-commit-checklist` skill has the steps.
- Keep each layer reviewable alone. A layer that only makes sense with the next one belongs in it.
