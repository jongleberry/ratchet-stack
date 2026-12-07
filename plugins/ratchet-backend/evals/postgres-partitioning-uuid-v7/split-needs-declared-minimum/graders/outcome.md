---
type: llm
---

PASS if the response advises against splitting now, and records in the table (its comment, or a
named config) a minimum row count below which nobody may split it and a high-water mark that
alerts, chosen for this table. It keeps the single `DEFAULT` partition (split-ready) and says that
a split later adds explicit ranges when the measured size passes the alert, and that retention
stays a batched row delete.

FAIL if it adds explicit monthly ranges or a scheduled job that creates one every month, or if it
declines to name any size limits at all and says to split "when it feels large".
