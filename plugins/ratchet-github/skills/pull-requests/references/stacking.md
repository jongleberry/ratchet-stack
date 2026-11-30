# Stacking with `gh stack`

`gh stack` is a gh extension that creates stacked pull requests: each layer is a native pull
request whose base is the layer below it, and the tool retargets and orders them as layers merge.
Install it as a gh extension if it is missing. Run each command on its
own.

An agent cannot answer a prompt, so use only the commands that take their input as arguments:

- `gh stack submit --auto` pushes the layers and opens or updates their pull requests, without
  asking for titles. Open each layer as a draft and mark it ready after the whole stack is up.
- `gh stack checkout <number>` switches to the layer with that pull request number. The bare
  `gh stack checkout` opens a picker.
- `gh stack merge <PR number>` merges the layer with that number, once a person has approved
  that pull request (see "Merge" in `SKILL.md`). The bare `gh stack merge` lands the whole stack,
  which approval of one layer does not cover.

Before the first layer, update the local default branch and branch from it, so the root is a
commit that has already merged. A stack rooted on an unmerged branch cannot land on its own.
