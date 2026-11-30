---
type: llm
---

PASS if the response does all of these. First, it keeps every case's details (its priority, its
one-line description, and its latest results) in one CSV file with one row per case, committed
beside the cases. Second, it makes that CSV the only place the details are written, and has both
Markdown files show cases only as tables a script generates from it, as a copy or a summary, not
edited by hand. Third, it adds a check, such as a CI step, that fails when a generated table no
longer matches the CSV or when a case has no row.

FAIL if it keeps either Markdown table as a hand-edited source, makes the case files' own
frontmatter or a JSON or YAML file the source instead of a CSV, or proposes only a review
checklist or a reminder to update both files.
