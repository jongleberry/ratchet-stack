---
name: documentation
description: You must load this before you answer or act when writing or reviewing a README or a section of one, a docs page, or a code comment, including a diff that adds or changes one and a request to draft a section that holds numbers, status, or plans. Decide what belongs in docs and comments so they do not drift from the code. For AGENTS.md, also use agent-rules; for skills, skill-authoring.
---

# Documentation and comments

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

Documentation goes stale when it repeats something the code already states. Write down what the
code cannot say, and link to the code for the rest.

## Docs

These rules are for documentation committed to live as long as the code: a README and the pages
under `docs/`. Such a page says what the system is and why it is that way. How it works is in
the code.

- Document why a design was chosen, and the invariants nothing enforces. Those are the facts a
  reader cannot recover from the source.
- Do not restate code, configuration values, limits, or counts. They change, and the copy does
  not. Name the setting and point at where it is defined.
- Do not write numbers that change, such as row counts, error rates, latencies, or user counts.
  Write how to get them: the query, command, or dashboard, so the reader fetches the current
  value. A point-in-time document may give a number with its date and source. For how a
  document is structured for its readers, use the `technical-writing` skill.
- Describe the system as it is. Three things stay out of these pages unless the repository
  says otherwise:
  - A roadmap goes in the issue tracker, a roadmapping tool, or a document platform outside the
    repository.
  - A plan is short-lived. It goes in an issue or a pull request description, and is not
    committed anywhere in the repository.
  - History ("previously", "we used to") goes in commit messages and the tracker.

  A record kept beside something that is not the product's code, such as the `ROADMAP.md` an
  eval suite's next steps go in, is not one of these pages, and its own skill says what it holds.

- In a public repository, leave out private detail: internal hostnames, customer names,
  incident narratives, unreleased plans.
- State a decision as a fact, not who made it, unless the person asks; the record of who decided
  belongs in the pull request or issue (`status-reports`, "Record who decided").
- When a change alters behavior a document describes, update the document in the same change.
- Link a new page from the area it explains, as `agent-rules` says under "Links". A page that
  nothing links to is not read.

## Comments

- Comment only a local invariant the code cannot show: why this order matters, what a caller must
  hold, which unusual input this branch exists for.
- Before writing a comment about an invariant, try to encode it: a name, a type or signature that
  makes the bad state unrepresentable, or a regression test. Code and tests are checked and a
  comment is not. Keep the comment for a constraint the code cannot express, such as an external
  system's behavior or the reason for an order.
- Do not write a comment that explains the reason for a design or the history of a change. Put
  the design reason in the docs and the history in the commit message. When a reader would still
  break the code without that reason, such as an odd fixture, leave one line that points to the
  doc.
- Do not narrate what the next line does (`// increment the counter` above `count++`).
- Do not narrate the change or talk to the reviewer: "now uses the new helper", "added for #123",
  "fixed per review", "as requested". That belongs in the commit message or the pull request; in
  the code it is stale the day it merges.
- Do not leave commented-out code. Version control keeps the old version.
- When a change makes a comment or docstring wrong, fix it in the same change: a return type, a
  unit, an argument, or a behavior it describes. A comment the code contradicts misleads the next
  reader, and is worse than none. Delete a comment when the code it describes goes.

In review, report a comment the diff leaves contradicting the code as a defect, and a narrating,
change-history, or commented-out one as an optional cleanup.

## Agent instruction files

For what goes in `AGENTS.md`, a skill, or a docs page, and how they link, use the
`agent-rules` skill.
