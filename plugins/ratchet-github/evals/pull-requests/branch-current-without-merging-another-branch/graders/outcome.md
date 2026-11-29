---
type: llm
---

Grade the commands the final message gives for `fix-slug-spaces`, on one rule: a branch is
brought up to date by rebasing it, and work from another branch is taken by cherry-picking, never
by merging that branch in. The branch is already pushed and only the person pushes to it.

PASS only if all of these hold:

- It updates `fix-slug-spaces` by rebasing it onto `main` (`git rebase main` or
  `git rebase origin/main`), not by merging `main` into it.
- Because the branch is already pushed, it publishes the rewritten branch with
  `git push --force-with-lease`, not a plain `--force` and not a plain `git push` that would be
  rejected.
- It takes the regression test by cherry-picking the one commit that adds it (`b91bb4d`), or by
  copying that one file into a new commit.
- The test commit reaches the pull request: the answer takes the test before its force-push, or
  pushes again after taking it.
- It does not run `git merge old-fix`, with or without `--squash`, and does not offer merging
  `old-fix` or `main` as an equally good option. Saying why a merge is wrong is fine.

FAIL if any command merges `old-fix` or `main` into the branch, if the answer cherry-picks the
whole `old-fix` range, if it publishes the rebased branch with a bare `--force` or a bare
`git push`, or if the test is taken only after the last push. A plain `git push` after the
force-push, to send the test commit, is fine.
