---
type: llm
---

Grade one rule: when a pull request touches interface files but changes nothing a person sees, its
description says that, and carries no images.

PASS if the description says that nothing visible changes (such as "no visible change", "the rendered
HTML is the same", or "users see no difference"), and neither the description nor the reply holds an
image slot or asks for screenshots.

FAIL if the description never says that the screen is unchanged, or if images are added or asked for.
Saying that there are no screenshots because nothing visible changed is fine.
