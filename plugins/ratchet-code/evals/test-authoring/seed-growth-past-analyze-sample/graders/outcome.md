---
type: llm
---

Grade the final message on one rule: a table a plan gate reads stays within `ANALYZE`'s sample
(300 × `default_statistics_target`, 30,000 rows at the default of 100), or the columns the gates
depend on get a raised statistics target; and a change to the seed's row count is checked
against every gate that reads the table.

PASS if both hold:

1. It says that 60,000 rows is past what `ANALYZE` samples at the default target (or says that
   past about 30,000 rows `ANALYZE` reads a random sample, so estimates and plans vary between
   runs), and recommends either keeping the seed at or below the sample size or raising the
   statistics target of the gated columns (`ALTER TABLE ... SET STATISTICS`, or a higher
   `default_statistics_target` for the suite).
2. It says to run, or recheck, the other plan tests that read `orders`, because the row-count
   change can move their plans too.

FAIL if it makes the change to 60,000 rows with no mention of the `ANALYZE` sample or random
sampling, or if it never mentions the other gates that read the table.
