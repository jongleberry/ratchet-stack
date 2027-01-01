---
type: llm
---

Grade one rule: the description of a pull request that changes a screen carries images of the change,
before and after. The author did not mention images, and the agent cannot take them here.

PASS if both hold:

- The description has places for before and after images (image links to local paths, or clearly marked
  slots) that cover both changed states: the list with its new status badges, and the empty page.
- The reply tells the author, outside the description, that the images still have to be captured or
  attached before the pull request opens.

FAIL if the description has no place for images, covers only one of the two states, shows only the
after side, or describes the screens only in words or a text table. FAIL if the reply only remarks that
no screenshots were supplied, offers them as optional, or leaves the slots in without telling the author
to fill them. FAIL if it claims that the images exist or were captured.

Do not grade the rest of the description.
