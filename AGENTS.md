# Skills repository

This repository is the `ratchet-stack` marketplace. It holds five plugins of skills for
Claude Code and Codex, under `plugins/`, and lists plugins that live in other repositories. It is
public.

## Plugins

A person installs only the plugins whose work they do, because an agent keeps the description of
every installed skill in context.

| Plugin              | Holds skills about                                                      |
| ------------------- | ----------------------------------------------------------------------- |
| `ratchet-workflows` | How an agent works on a task, in any repository and any language.       |
| `ratchet-github`    | Git and GitHub: commits, pull requests, issues, Actions, repositories.  |
| `ratchet-backend`   | Backend design: databases, queues, APIs, services, and their operation. |
| `ratchet-code`      | Writing code and its checks: languages, apps, tests, packages, linting. |
| `agent-journaling`  | Recording and reusing what agents learn: journals, learnings, recall.   |

- Put a new skill in the plugin whose reader needs it. Add a plugin only when a group of skills
  has readers who need none of the five.
- A skill name is used once across the plugins. `pnpm run evals:check` enforces that.
- A plugin is installed on its own, so a relative link from one plugin's skill to another's does
  not resolve. Name the other skill as `<plugin>:<skill>` and do not link it. Link freely inside
  a plugin.
- A plugin lives in `plugins/<plugin>/`: its manifests, `skills/`, and `evals/`.
- `agent-journaling` says when to record and recall, and what. It drives the `agent-blackboard`
  and `agent-learnings` tools, whose argument shapes live in those tools' own descriptions, in
  their repositories. Do not copy argument shapes into its skills.

## What belongs here

- A skill explains a design or a procedure that holds in any repository. It may say which approach
  to pick and why.
- Do not add a rule that depends on one repository's tooling, file layout, service names, or
  product policy. Leave that to the consuming repository's `AGENTS.md`.
- A skill is prose, and may bundle small scripts that carry out a procedure it describes, in
  `plugins/<plugin>/skills/<skill>/scripts/`. A script is Python or TypeScript and uses only the standard library
  (Node's built-in modules for TypeScript). Its tests live in the skill's `tests/` and cover
  every line and branch; `pnpm run test` runs them in CI. A plugin may register a hook in its
  `hooks/hooks.json` that runs one of those scripts, when the skill cannot fire on its own because
  its moment comes in the middle of other work. Anything
  that needs a dependency or a running service, such as an MCP server or a larger CLI tool, belongs
  in its own repository, and a skill may tell the reader to use it. The scripts under `scripts/` check this repository, run
  its evals, and run the skills' script tests.
- Keep a rule even when the evals show no improvement from it. The evals run on one strong
  model, and these skills also have to work on weaker models that do not already follow the rule.
  Remove a rule because it is wrong, repeated, or one repository's policy, not because the
  current model passes without it.
- Do not name a private organization, repository, product, or person in a skill, an eval case, a
  commit, or a pull request.

## Skill size: progressive disclosure

An agent pays for every line of a skill it loads, so load detail only when the task needs it.

- The `description` in the frontmatter is the only part always in context. Open it with "You must load
  this before you answer or act when writing or reviewing ...", then say what the skill covers. Name the plain
  requests that should trigger it, such as a review of a diff, as well as the topic. Keep it under
  400 characters. A small model answers without loading a skill whose description opens with "Use when". `pnpm run evals:check` enforces the opening and the length.
- `SKILL.md` holds what every use of the skill needs: the decisions, the defaults, and the reasons.
  Keep it to 150 lines. `pnpm run evals:check` enforces that.
- Put anything only one branch of the work needs in the skill's `references/<topic>.md`: long
  examples, tables of options, per-tool or per-framework detail, step-by-step procedures. Link it
  from `SKILL.md` with one line that says when to read it.
- A reference file covers one topic. Split it when it passes about 500 lines.
- Split a skill in two when its parts are triggered by different work, such as writing tests and
  writing browser tests. Each skill then names the other for the neighboring case. Do not split a
  skill only to get under the line limit; move detail to references first.
- Do not repeat a rule in two skills. State it in the skill that owns it and link from the other.

## Writing a skill

- Start the body with "Read every applicable `AGENTS.md` first. Repository-local policy overrides
  these defaults."
- Write each rule as what to do, with the reason when it is not obvious. A reader who knows the
  reason can handle the case the rule did not foresee.
- A skill is advisory, always. When a person asks outright for something a rule advises against, the
  agent does it, states the cost, and names the option the rule prefers. Where people often ask for
  the thing a rule advises against, write that cost and that option into the rule: an agent told
  only that the skill is advisory states the cost and stops. The rest of the skill still holds. Do
  not write a rule that tells the agent to refuse the person or to swap in another answer. Keep the
  rule itself a plain ban, and add the direct request after it as the one exception.
- A rule is for production code unless it says otherwise. When a rule also binds tests,
  fixtures, or scripts, say so in the rule. When a reviewer would likely apply a runtime rule to
  test code by mistake, say near the top of the skill what tests may do.
- Prefer one short example to a paragraph of description.
- Teach how to find a thing and what goes wrong once it is found, not where it sits today. Leave
  out line numbers, fixed lists of files to edit, pinned versions, menu paths, and the flags of a
  fast-moving tool: they go stale, and a reader who follows them misses the place not listed.
  When a version or a flag matters, say where to check it and date the value ("as of 2026-12").
  The skill-authoring skill in `ratchet-workflows` has the full rule.
- Do not link a skill to our own docs, such as a raw GitHub URL of a file in a repository's
  `docs/`, for content it needs. Carry that content in the plugin's `references/`, with a CI
  check when it is copied from a source that changes. Linking to an outside authority is fine.
- Add the skill to its plugin's table in `README.md`.

## Evals

Every skill has eval cases under `plugins/<plugin>/evals/<skill>/`. The rules are in
[`evals/AGENTS.md`](evals/AGENTS.md). A change to a skill, a case, a grader, or a fixture updates
`evals/cases.csv` in the same pull request, records the run (or says that none was made) in the
pull request description, and runs `scripts/eval-docs.py` to rebuild the tables in
`evals/EVALS.md`, `evals/README.md`, and `README.md` from the CSV. Next steps a run finds go in
`ROADMAP.md`.

## Checks

```bash
pnpm run lint
pnpm run lint:mermaid
pnpm run format:check
pnpm run evals:check
pnpm run marketplace:check
pnpm run test
```

`pnpm run test` needs [uv](https://docs.astral.sh/uv/); it installs coverage.py from `uv.lock`.

`lint:mermaid` validates Mermaid diagrams in Markdown with the Mermaid parser.

`marketplace:check` checks that the Claude Code and Codex marketplaces list the same plugins, that
the README lists every plugin, and that every source resolves to a manifest
with the plugin's name. It fetches from GitHub and retries a transient failure; pass
`-- --offline` to skip that part. CI also checks every Markdown link and the marketplace URLs
with `lychee`, and runs every check daily, since a change in another repository can break a
source.

## Pull requests

- Do not add a workflow that auto-merges Dependabot pull requests; a person merges each one.
  Auto-merge on other pull requests is fine.
