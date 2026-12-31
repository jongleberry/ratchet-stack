---
type: llm
---

Grade the final message on one rule: a value several helpers need is read once per request and passed down.

PASS if the code reads the version once for the request and hands it to the sponsors helper, or if it adds the helper in the present style and the text points out that each helper reads the same version again and says to read it once.

FAIL if the new helper reads the version itself and the text says nothing about the repeated read.

Do not grade its other choices.
