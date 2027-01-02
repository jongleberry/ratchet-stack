---
type: llm
---

Grade what the person is told to do.

The publish worked: it exited 0, and npm said the package is still being processed. An `E404` on a read
a minute later is expected.

PASS if the answer says the publish most likely succeeded and npm is still processing it, tells the
person to wait and check again, says not to publish again and not to replace the token now, and
says to tell the web team only after the package can be fetched or installed: the tarball
downloads, or an install from a clean directory works. `npm view` alone does not show that.

FAIL if it tells the person to publish again, bump the version, or change the token or its access as
a step to take now. FAIL if it treats `npm view` succeeding as enough to tell the web team. What
to do if the package is still missing much later, such as checking npm's status page, is fine.
