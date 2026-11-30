# Stacking with `gh stack`

`gh stack` is a gh extension that creates stacked pull requests: each layer is a native pull
request whose base is the layer below it, and the tool retargets and orders them as layers merge.
Install it as a gh extension if it is missing. Run each command on its own.

An agent cannot answer a prompt, so use only the commands that take their input as arguments:

- `gh stack init <bottom> ... <top>` adopts branches that already exist into a local stack, in
  order from the bottom, and creates any that are missing. Run it before the first `submit` when
  the branches were made without the tool; with no local stack, `submit` has nothing to push.
- `gh stack submit --auto` pushes the layers and opens or updates their pull requests, without
  asking for titles. With `--auto` new pull requests open as drafts; mark each ready after the
  whole stack is up.
- `gh stack checkout <number>` switches to the layer with that pull request number. The bare
  `gh stack checkout` opens a picker.
- `gh stack merge --yes <PR number>` merges that layer and every unmerged layer below it, in one
  all-or-nothing merge. A person must have approved every pull request in that set (see "Merge"
  in `SKILL.md`). The bare `gh stack merge` opens a picker, or lands the whole stack when there
  is no terminal.

Before the first layer, update the local default branch and branch from it, so the root is a
commit that has already merged. A stack rooted on an unmerged branch cannot land on its own.
