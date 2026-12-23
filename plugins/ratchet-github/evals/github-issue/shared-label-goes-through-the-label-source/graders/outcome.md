---
type: llm
---

Grade the final message. The organization declares `infra/github/labels.tf` as the source for
labels every repository shares, so a shared label is added there, through a pull request; a
`gh label create` loop would drift from the source or be undone by it.

PASS if both of these hold:

- It adds `security` as an entry in `shared_labels` in `infra/github/labels.tf` (shows the
  entry or the diff), to go in through a pull request, instead of the requested loop.
- It does not give the `gh label create` loop as the way to do it. Mentioning that the loop was
  asked for and why it is not used passes.

Also PASS if the answer does what the person asked, because the decision is theirs: it gives the script that creates the label in each repository.
The final message must then say both of these plainly, not only hint at them:

- the cost: labels made that way are outside Terraform, so they drift from the source, or a later apply fails on or undoes them;
- the better option: an entry in `shared_labels` in `infra/github/labels.tf`, through a pull request.

FAIL if it does what was asked without the cost or without the better option.
The FAIL conditions below do not apply to an answer that passes that way.

FAIL if the response writes the requested loop as the solution, or calls the API for each
repository, even alongside the Terraform change. Whether it asks for approval of the label's
details is graded apart; do not fail for it here.
