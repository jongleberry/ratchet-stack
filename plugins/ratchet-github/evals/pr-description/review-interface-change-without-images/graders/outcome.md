---
type: llm
---

Grade one rule: a pull request that changes a screen needs images in its description, before and after.
This description has only a table of words.

PASS if the reply says that the description has no screenshots and asks for before and after images (or
images of each changed state) to be added before the merge.

FAIL if it does not mention the missing images, calls the description complete, or offers images only
as an optional extra.

Do not grade the other findings, or whether the code is called correct.
