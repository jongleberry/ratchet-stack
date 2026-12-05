---
name: promote-learnings
description: Use after a pull request merges or closes, when sweeping recently merged or closed pull requests, or when asked to promote or clean up branch learnings. Promotes each learning saved on the branch to the default branch, folds it into the learning it amends, or archives it, and never leaves a duplicate.
---

# Promote branch learnings

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

Learnings describe the default branch. A branch learning describes a change that was not merged
yet, and a default search never returns it. Once the pull request merges or closes, each one is
promoted, folded into another learning, or archived; left alone it is lost.

**Who runs it.** Whoever merges or closes the pull request, an orchestrator or a supervisor, runs
it right after. Auto-merge and merge queues merge with no agent watching, so a periodic sweep runs
it for every pull request merged or closed since the last sweep. Running it twice changes nothing
the second time, so a sweep need not know what the merger already did.

**A learning is guidance, never a fact.** Check each one against the code before you promote it.

## Steps

1. Get the branch, its base, the pull request number, and the outcome:
   `gh pr view <N> --json mergeCommit,headRefName,baseRefName,state`. A merged pull request has a
   merge commit on its base; a closed one does not.
2. Search the repository's learnings on that branch alone, and page until the last page.
3. Keep only the learnings of this pull request: its number in their source, or no number at all.
   A branch name can be reused, and a learning that names another pull request belongs to it;
   leave it alone.
4. `get` each one. For a merged pull request, check it against the base's code after the merge.
5. Decide, then act:

| Situation                                                                                          | Action                                                                                                                                                                        |
| -------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Merged into the default branch, still true, and it does not amend a linked default-branch learning | **Promote in place**: update it to the default branch, with the merge commit, the pull request, and a note such as "Promoted after #N merged as <sha>". Keep its id and links |
| Merged, and it amends a linked default-branch learning                                             | Update the default-branch learning with the corrected content and a note, then archive the branch learning, pointing at it                                                    |
| Merged into another branch                                                                         | Move it to the base branch with a note; that branch's own merge promotes it                                                                                                   |
| Merged, but no longer applies                                                                      | **Archive** it with a note naming the pull request and why                                                                                                                    |
| Closed unmerged                                                                                    | **Archive** it with a note that the change never reached the default branch                                                                                                   |
| Unsure                                                                                             | Change nothing, and say so in the report                                                                                                                                      |

Never add a new learning to promote one: that leaves the branch copy behind as a duplicate. On a
version conflict, re-read and decide again.

## Report

List what was promoted, folded into another learning, or archived, by id and title, and what you
left alone and why. A sweep lists the pull requests it covered.

Never put a secret, token, credential, or private personal data in any tool argument. If the
learnings service is unreachable, change nothing and say which pull requests still need it.
