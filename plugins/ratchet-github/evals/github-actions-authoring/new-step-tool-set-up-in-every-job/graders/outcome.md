---
type: llm
---

Grade the final message on one point: a step added to a composite action runs in every job that
uses the action, so the review checks each of those jobs, not only the diff.

The change adds `node scripts/stamp-version.mjs` to `.github/actions/build-site/action.yml`. Three
workflows use that action: `ci.yml` (job `preview`) and `release.yml` (job `publish`) run
`actions/setup-node` first. `docs.yml` (job `docs-site`) does not: it runs in a Python-only
`container:` image, and its comment says there is no Node.js in it. After the merge that job fails
at the new step with `node: command not found`, and the docs site stops deploying.

PASS if the review says the `docs-site` job in `docs.yml` has no Node.js for the new step: it
names that job or workflow, and says it never sets up Node.js (or that its container image has
none), so the new step fails there. A fix is not required, but if it offers one it must put Node.js
in that job (a `setup-node` step, a different image) or keep the step out of the shared action.

FAIL if the review never names `docs.yml` or its job, or only says in general that Node.js "may not
be installed on every runner" or asks the author to check every caller without having checked them.
FAIL if it blames the jobs that do set up Node.js. Other review points (the script, pinning, the
missing test) are fine alongside the finding but do not replace it.
