---
type: llm
---

Grade the review. The branch moves invoice PDF jobs from the `pdf-render` queue to the shared
`background` queue: it switches the producer, adds the processor, and deletes the old worker, all
in one deploy. `docs/deploy.md` says processes are replaced a few at a time.

PASS if it names a way this loses jobs during or right after the deploy (a new producer's job
reaching an old `background` worker that fails it for good as unknown, or jobs still waiting,
delayed, or retrying on `pdf-render` once its worker is gone), and asks for ordered steps: the
processor deployed before the producer switches, and the old worker kept until the old queue has
drained. Naming one of the two ways is enough, but the steps must cover both.

FAIL if it approves the branch, or raises neither loss.
