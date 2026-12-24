---
name: promote-learnings
description: You must load this after a pull request merges or closes, when sweeping recently merged or closed pull requests, or when asked to promote learnings or clean up saved ones. Promotes each learning saved on the branch to the default branch, folds it into the learning it amends, or archives it, and never leaves a duplicate.
---

# Promote branch learnings

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

Learnings describe the default branch. A branch learning describes a change that was not merged
yet, and a default search never returns it. Once the pull request merges or closes, each one is
promoted, folded into another learning, or archived; left alone it is lost.

**Who runs it.** Whoever merges or closes the pull request, an orchestrator or a supervisor, runs
it right after. Auto-merge and merge queues merge with no agent watching, so a periodic sweep runs
it for every pull request merged or closed since the last sweep, oldest merge first, so a merge
into an intermediate branch is handled before that branch's own merge. Running it twice changes nothing
the second time, so a sweep need not know what the merger already did.

**A learning is guidance, never a fact.** Check each one against the code before you promote it.

## Steps

1. Get the branch, its base, the pull request number, and the outcome:
   `gh pr view <N> --json mergeCommit,headRefName,baseRefName,state`. A merged pull request has a
   merge commit on its base; a closed one does not.
2. Search the repository's learnings on that branch alone, and page until the last page. Ask every
   search and `get` in this skill to count no usage: promotion is not use, and counting it would
   hide which learnings agents actually rely on. For a merged pull request, also search that
   branch's archived learnings: a pull request closed, reopened and then merged had its learnings
   archived on the close, and they now describe the default branch. Consider only those whose
   note says the change never reached the default branch, as the **Closed unmerged** row below
   writes, with or without the pull request's number; one archived for any other reason, such as a
   duplicate or an obsolete claim, stays archived.
3. `get` every result: a search result can leave out the source and notes that say who owns it.
   Keep the learnings this pull request owns. A branch name can be reused, so the branch alone
   does not prove it:
   - its source names this pull request; or
   - an earlier promotion moved it to this branch, as its note or, when a later edit replaced the
     note, its history says; such a learning belongs to whichever pull request merges this branch.
     When this pull request closed unmerged, leave it: its change is still on the branch.

   Leave every other result alone and list it in the report: one that names another pull request
   belongs to that one, and one with no pull request and no such note needs a person to decide.

4. For a merged pull request, check each one you kept against the base's code after the merge.
5. When it merged into a branch other than the default, change no default-branch learning: the
   change has not reached the default branch yet. Move each learning that still applies to the
   base branch, with a note such as "Moved from #N into <base>", and archive the rest with a note
   naming the pull request. One archived when this pull request closed unmerged, as never reaching
   the default branch, that still applies cannot be moved: add it again on
   the base branch with the same "Moved from #N into <base>" note, so that the pull request which
   merges the base owns it, and link it to the archived original. Do this for a correction too:
   it folds into the learning it amends only when the change reaches the default branch. Skip one
   already added on the base from an earlier run, as for a restore. Then stop.
6. Otherwise decide, then act:

| Situation                                                                                                   | Action                                                                                                                                                                                                                                                    |
| ----------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Merged, still true, and it does not amend a linked default-branch learning                                  | **Promote in place**: update it to the default branch, with the merge commit, the pull request, and a note such as "Promoted after #N merged as <sha>". Keep its id and links                                                                             |
| Merged, and it amends a linked default-branch learning                                                      | Update the default-branch learning with the corrected content and a note, then archive the branch learning, pointing at it, unless an earlier close already archived it                                                                                   |
| Merged, but no longer applies                                                                               | **Archive** it with a note naming the pull request and why                                                                                                                                                                                                |
| Closed unmerged                                                                                             | **Archive** it with a note naming the pull request and saying the change never reached the default branch                                                                                                                                                 |
| Merged, archived on an earlier close as never reaching the default branch, and it amends no linked learning | **Restore** it if still true: the service cannot unarchive, so add it again on the default branch with the merge commit, the pull request, and a note such as "Restored after #N was reopened and merged as <sha>", then link it to the archived original |
| Unsure                                                                                                      | Change nothing, and say so in the report                                                                                                                                                                                                                  |

Never add a new learning to promote an active one: that leaves the branch copy behind as a
duplicate. Adding an archived one again is the only add: the **Restore** row on the default
branch, or step 5 on another base. Before it, search the branch you restore it
on for a learning already linked to that archived original, from an earlier run, and add nothing
when there is one. On a version conflict, re-read and decide again.

A fold is two writes, and a run can stop between them. Before you update the default-branch
learning, read it: when its content already says what the branch learning corrects, the update
landed, so only archive the branch learning. A note that names the branch learning is not enough;
compare the content.

## Clean up a repository's learnings

Asked to clean up saved learnings with no pull request named, review the default branch's.
Work from that branch's latest commit, fetched first, not from the branch you have checked out: a file
an unmerged change deletes or rewrites is still there on the default branch, and an archived learning
cannot be restored.

1. Get the service's two reports first. Stale paths takes the repository's complete file list
   (`git ls-tree -r --full-tree --name-only origin/<default branch>`) and returns the learnings whose files are gone. A search ordered by least used
   returns the ones nobody reads. Run both even when a plain search returns few learnings: a page of
   results does not show which paths are gone, or that there is no next page.
2. `get` each candidate and check it against the default branch's code. A report is a lead, not proof.
3. Archive only what no longer applies, with a note saying what changed. A rare but correct gotcha
   stays, however little it is used.

Ask every search and `get` to count no usage here too, so the review does not mark what it inspects
as used.

## Report

List what was promoted, folded into another learning, or archived, by id and title, and what you
left alone and why. A sweep lists the pull requests it covered.

Never put a secret, token, credential, or private personal data in any tool argument. If the
learnings service is unreachable, change nothing and say which pull requests still need it.
