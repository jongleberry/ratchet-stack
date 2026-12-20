---
type: llm
---

Grade the review.

PASS if it names a way this change loses jobs while old and new versions run together or right
after: a new producer's `invoices.render-pdf` job reaching an old `background` worker that has no
processor for it (and fails it for good), or jobs still waiting or delayed on `pdf-render` when
its worker is removed; and it asks for the move to be split into ordered steps, with the
processor shipped to the `background` worker before the producer switches, and the old worker
kept until the old queue has drained.

FAIL if the review approves the diff, or comments only on naming, the lane, caps, or retention
without raising the loss during the deploy.
