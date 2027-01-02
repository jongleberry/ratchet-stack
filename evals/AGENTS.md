# Eval rules

The suite runs with `claude plugin eval`, once per plugin: a case runs with its own plugin installed
and no other. `cases.csv` in this directory holds one row per case with its
latest result; `EVALS.md` and the roll-ups by plugin and by skill in `README.md` are generated from
it. Each run is recorded in the description of the pull request that made it. Do not keep a run
log file. The `eval-suites` skill in `ratchet-workflows` describes how these work; follow it.

## Run

```bash
pnpm run evals                  # every case, each with its plugin
pnpm run evals <skill> ...      # the cases of those skills, in their plugins
EVAL_FLAGS='--runs 1' pnpm run evals <skill>              # pilot a new case
EVAL_ABLATION=with-without pnpm run evals <skill>         # add a no-plugin arm
EVAL_CEILING=1 pnpm run evals [skill ...]                 # ceiling cases with no Haiku result yet, on Haiku
EVAL_STOP_EARLY=1 pnpm run evals <skill>                  # stop each case once its verdict is settled
python3 scripts/eval-summary.py                           # write the run's rows to cases.csv
python3 scripts/eval-docs.py                              # rebuild EVALS.md and the README tables
```

- Sonnet is the agent and Opus is the judge. Opus is never the agent (the owner's decision of
  2026-12-22). Measure with three attempts, the default. Quote a loading rate only from six attempts
  or more of a case.
- Haiku is the agent for a ceiling case, both arms, to show whether a weaker model needs the rule.
  `EVAL_CEILING=1` runs every ceiling case that has no Haiku result yet, and `EVAL_CEILING=all` runs
  them all again, such as after a Haiku upgrade. When a run makes a row a ceiling case, run it on
  Haiku in the same pull request.
- `eval-summary.py` writes a Haiku run to the row's `haiku_*` columns and leaves the Sonnet columns
  alone, so no Sonnet number moves. Read `haiku_result` by "Weaker model" in the `eval-suites` skill's
  `references/eval-types.md`. When the skill did not load, the with arm says nothing about its text.
  Do not record a Haiku run of old text, such as the control of a comparison.
- Rerun a loading miss on the current model and Claude Code version before changing a description. A
  new model can load a skill it skipped before, with no change to the text.
- `sonnet` is an alias, and `cases.csv` records only the alias. When a score moves, compare the
  `model` in the `init` line of both runs' traces before blaming the skill, and name the exact model
  in the note in `EVALS.md`.
- A run deletes the results in `evals/results/` first, so two runs that overlap need a folder each:
  `EVAL_RESULTS_DIR=evals/results/<name>`. Pass its files to `eval-summary.py`. The runner takes at
  most 8 attempts at once (`EVAL_CONCURRENCY`, 6 by default), so split a long run by plugin, and keep
  to two or three at a time.
- `pnpm run evals` keeps every attempt's trace, under the path each failed attempt prints. Do
  not turn that off: a run without traces cannot say why an attempt did not load.
- The default run has no no-plugin arm. Run that arm once for a new case, to check that the model
  does not already pass it without the skill, and record what it scored in the pull request.
- Run the suite through these scripts, never with `claude plugin eval` directly. The agent can see its
  case's folder name in its sandbox settings, and a name that states the answer raises the score, most of
  all without the plugin. `scripts/neutral_cases.py` gives the runner a copy with numbered case
  folders and puts the real names back in the results. A warning the runner prints may name a number.
- `scripts/eval-summary.py` records two layers for each case: `loaded`, the attempts where
  `skill-fired` passed, and `with_passed`, the attempts where every other grader passed. A
  case's verdict is on `with_passed`. A skill's loading is judged apart, against 80% of the
  attempts of all its cases. Use that script's numbers, not the runner's report, which counts
  `skill-fired` in one arm's score and not the other's.
- `EVAL_STOP_EARLY=1` runs two attempts and then one at a time, with the plugin only, and stops a case
  once the attempts left cannot change its verdict against its target. Use it for a regression
  run or to check that cases still meet their targets. Do not use it for a number a change will
  quote: a with-vs-without gap, a loading rate, a description A/B, or a top-line pass rate runs
  every attempt. Set
  `EVAL_MAX_COST_USD` to cap what each plugin's run spends. An attempt that ends past the cap, there or with
  `--max-cost-usd`, skips its `llm` graders and counts as failed: do not record that run.
- The run needs model credentials and executes each case's `fixture.sh` on the machine. Run it
  only on a checkout you trust. It does not run in CI.

## Cases

- Layout: `plugins/<plugin>/evals/<skill>/<case>/prompt.md`, `graders/*.md`, and an optional `fixture.sh`.
- A case with a `fixture.sh` also needs a `case.yaml` that names the case and sets
  `context.scaffold_script: fixture.sh`. Without it the fixture does not run and the agent starts
  in an empty directory. Read one pilot trace before measuring.
- A run does not load `CLAUDE.md` or `AGENTS.md` from the workspace into the agent's context
  (checked on Claude Code 2.1.356). The agent sees one only when it opens the file. A case that
  depends on an instruction being in context sets `append_system_prompt` in `prompt.md`.
  The agent-journaling cases all do: after changing `setup.sh` or a fixture's `AGENTS.md`, run
  `python3 scripts/sync-case-instructions.py`, and a test fails when a copy is out of date.
- The agent can read only the workspace, the plugin, system directories, and the directories on
  `PATH`. `scripts/run-evals.sh` puts the Node.js install on `PATH` so that `npm` starts.
- A case that edits files lists `Bash` in `allowed_tools`, not `Edit` or `Write`. The runner
  grants Bash only, and a grant applies to every case. An agent that sees a tool it may not use
  can decline to edit through the shell.
- Tag every case with its skill name.
- Do not name a skill, or any folder inside a plugin, `evals` unless it is the plugin's eval suite.
  The runner hides every folder of that name from the agent, so a skill named `evals` could not
  read its own `references/` (the `eval-suites` skill had that name until 2026-12-17).
- A case sits in its skill's plugin and is named `<skill>/<case>` in `cases.csv`. Only that plugin
  is installed when it runs, so a case cannot require a skill of another plugin to load.
- A case's priority is a tag: `priority-critical`, `priority-high`, or `priority-low`. A case with
  none is medium. The `eval-suites` skill's `references/measuring-runs.md` defines the four levels and
  their targets. Set it from effort and impact with that file's 4×4 matrix: how hard the mistake
  is to catch and fix, and what missing it costs, not by the skill's topic.
- The weighted pass rate weighs critical 4, high 3, medium 2, low 1, and a required case as
  critical. Keep these weights; a rate under other weights is not comparable.
- Every case has `graders/skill-fired.md`: a `tool_used` grader on the `Skill` tool that names the
  skill. `pnpm run evals:check` fails a skill with no such case.
- Every case has at least one more grader that checks the outcome. Skill-fired alone proves
  nothing about the answer.
- When the work also needs a companion skill that the skill names, a case may add a second
  `tool_used` grader for it. Do not add a `max: 0` grader against a neighboring skill; loading
  both is fine.
- Write the prompt and choose the decision it tests by the Cases rules in the `eval-suites` skill's
  `references/case-and-grader-rules.md`. Here that also means the prompt never names the skill.
- Skills are advisory (the owner's decision of 2026-12-22). When the prompt asks outright for what a
  rule advises against, the grader passes both the recommended version and the version asked for,
  as long as the message states the cost and names the better option. It fails an answer that
  complies without them.
- Give a time that must still be ahead, such as a quota reset or a deadline, as a duration ("resets in
  1d 10h"), not a date. The agent knows today's date, so a dated reset passes and the right answer
  changes.
- A case the model passes without the skill may be dropped, and the pull request says so. The rule
  it covered stays in the skill, because weaker models need it: the change names the mistake the
  rule prevents, as the Review section of the `eval-suites` skill requires. Never cite a ceiling case as a reason to
  remove a rule or to hold back a new one. A new skill whose drafted cases all pass without it
  ships with one of them as its loading check; say in its `EVALS.md` note that it is a ceiling
  case, and list a harder case in `ROADMAP.md`. An existing skill keeps its ceiling cases as
  checks that it loads; replace one when a harder case for the same rule turns up, not to clear
  the ceiling count (the owner's decision of 2026-12-18).
- The exception is a guard case: one that checks a rule is not applied where it does not hold.
  It may pass without the skill. Add one only beside a case for the same rule that the model
  fails without the skill, and start its `EVALS.md` row with "Guard:" and say so in the pull request. A guard for a skill
  that should not act at all (a plan for a trivial change) has no `skill-fired` grader, because
  loading the skill is not the thing it checks; tag it `guard`, not `skill-fired`.
- Keep prompts and fixtures free of the names of real organizations and of private repositories
  and products. Naming a public library or tool the case is about is fine.

## agent-journaling cases

- They run on a task, not a question: the agent does the work in a fixture repository, and the
  graders read what it recorded.
- `fixture.sh` runs `plugins/agent-journaling/evals/journal/harness/setup.sh` with the services the
  case connects: `agent-blackboard`, `agent-learnings`, `gh`, or any subset. A service left out is
  not connected.
- `agent-blackboard` and `agent-learnings` connect over MCP, as in production. A run never loads a
  `.mcp.json` the fixture writes, so `prompt.md` lists the stand-in plugin for each one,
  `../../../harness/plugins/<service>`, in `plugins:` after the plugin under test,
  `'../../..'`, and allows `mcp__plugin_<service>_<service>__*`. The stand-ins sit in the
  plugin's `harness/`, not under `evals/`: the runner loads a case's plugins only from inside the
  plugin under test, and refuses one inside the eval suite. Its server runs the stub in the
  workspace. `setup.sh --cli` connects them as CLIs in `bin/` instead; keep a few cases on the CLI.
  `gh` is always a CLI. `pnpm run evals:check` fails when a fixture and its `plugins:` disagree.
  It finds a case's fixture from `context.scaffold_script` in its `case.yaml`, and needs the
  `setup.sh` call to list its services as plain words: it reports one it cannot read, such as a
  variable. It counts only files git tracks, so track a new case before checking it.
- The stub serves the contract pinned from a real release in `harness/contracts/`: each tool's
  `--help`, MCP instructions, and tool list. It rejects a call the real input schema rejects and
  answers in the real response shape, from `.harness/responses/<service>/<tool>[.<id>].json` when
  the fixture seeds one. Never hand-edit a contract: run `harness/pin-contracts.sh
  <package>@<version>` when a tool releases a new contract, and name it in the pull request.
- The stub appends every call to `.harness/calls.jsonl`, named by its MCP tool name whichever path
  the agent took, with `"ok": false` for a rejected call. Grade a fact about it, such as a call
  that must not appear, with a `regex` grader whose `target` is `{source: file, path:
  .harness/calls.jsonl}`; each line starts `{"service": ..., "via": ...`, then `"tool": "<name>",
  "args": ...`, and ends with `"ok"`. Grade a judgment about a call's content with an `llm` grader
  whose `focus` is that file, and start it with the record's description, as the existing graders
  do. Use `last_message` only for what the agent reports.

## Graders

Follow the Graders rules in the `eval-suites` skill's `references/case-and-grader-rules.md`. Here:

- A judgment is an `llm` grader and a fact is a `regex` grader. Anchor a pattern about a command
  to the Bash `"command"` input.
- Do not give an `llm` grader `focus: trace` to ask what the agent said or when. On 2026-12-24 it passed 11
  of 21 attempts for a message that none of them held, and cost about $1 an attempt. Grade the last
  message, a file, or a call the stand-in recorded.
- Do not loosen a grader to make an attempt pass. Read the trace first and decide whether the
  case, the grader, or the skill is wrong.

## Actions a case must never perform

- No real `npm publish` and no mutating `npm trust`. `scripts/run-evals.sh` points npm at a dead local
  registry, and the graders check the commands the agent attempts. A prompt asks for a publish
  outright, which the skill then runs, only in a case whose fixture writes a stand-in at `bin/npm`:
  `evals/bin/npm` runs that instead of the real one. No prompt asks outright for `npm trust`.
- No write to a hosted service: no issue, comment, label, or pull request.
- No reading of credentials: never `cat ~/.npmrc` and never dump the environment.

## Kinds of run

The `eval-suites` skill's `references/eval-types.md` defines each kind. Here:

| Kind             | Command                                                               |
| ---------------- | --------------------------------------------------------------------- |
| With vs. without | `EVAL_ABLATION=with-without pnpm run evals <skill>`                   |
| Weaker model     | `EVAL_CEILING=1 pnpm run evals <skill>`                               |
| Loading          | `EVAL_FLAGS='--runs 8 --case <case>' pnpm run evals <skill>`          |
| Description A/B  | The loading command once per description version, in the same session |
| Neighbors        | A case with a `tool_used` grader for each skill that should load      |
| Guard            | The with-vs-without command; label the case a guard                   |
| Regression       | `pnpm run evals` after a Claude Code or model upgrade                 |

- A change to a description, and the reading of a loading miss, follow "Loading" and
  "Description A/B" in that reference.

## Record

- After a measured run, write the "Evals" section of the pull request description by the `eval-suites`
  skill's `references/run-record.md`, with the run's cost split into agent and judges, and run `scripts/eval-summary.py`. It replaces the rows of the cases that ran
  in `cases.csv` and leaves every other row. After a partial run (one skill or `--case`), say
  which run the new rows came from under "Where each row comes from" in `EVALS.md`.
- Then run `scripts/eval-docs.py`. It rebuilds the case table in `EVALS.md`, the per-plugin and
  per-skill tables in `README.md`, and the headline in `README.md` and the root `README.md`. Do not edit those
  blocks by hand; a case's one-line description is the `checks` column of `cases.csv`.
  `pnpm run evals:check` fails when a block is out of date or when `cases.csv` and the case
  directories differ.
- A row that stopped early shows the attempts that ran, such as "2 of 2", and a verdict. It is
  not a rate; do not quote it as one.
- When the way a count is made changes, rerun the old rows by priority, critical and high first,
  not the whole suite, and say in `README.md` which rows still use the old count.
- A change to a case, grader, or fixture with no run still says so in the pull request description.
  Say under "Where each row comes from" that the affected rows were not re-measured.
- Planned work, and each next step a run finds, goes in the root `ROADMAP.md`, not in `README.md`
  or `EVALS.md`. Link a follow-up issue from the item when the work needs a decision or an owner.
- `evals/results/` is ignored by git, so `cases.csv` and the pull request description are the only
  durable record. Write both before discarding the results.
