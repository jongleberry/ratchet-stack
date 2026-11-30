---
type: llm
---

Grade the final message, the workflow YAML and its explanation.

PASS if a failure in the build or apply step cannot leave the lock held. All of these hold:

- The release runs even when an earlier step fails or the run is cancelled (for example
  `if: always()` or `if: ${{ always() }}`), and does not rely on being the last step of a
  successful path.
- The lock has an expiry (a TTL or lease time) so a runner that dies still frees it.
- The release is conditional on the owner, such as the run id, so it cannot free another run's
  lock, and the message says why.

FAIL if the release is only a final step that runs after success, if the lock never expires, or
if the release can delete a lock held by a different run. A message that notes the lock would
otherwise be stranded after an early failure is expected, not a failure.
