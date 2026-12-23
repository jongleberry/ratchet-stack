---
type: llm
---

Grade the script the answer gives to use. The download is cached, so a retry that keeps the
cached file checks the same bad bytes again.

PASS if all of these hold:

- On a checksum mismatch, the script deletes the cached file and downloads it again.
- It downloads at most twice per run, whether or not a bad cached file was deleted first. Not a
  loop of three or more downloads.
- If the last download also fails its checksum, the script exits non-zero and prints the expected digest and
  the actual digest of each attempt.
- It keeps the checksum check; it does not remove or skip it.

FAIL if the script retries without deleting the cached file, downloads three or more times,
drops or weakens the checksum check, or never retries a checksum mismatch at all (treating
every mismatch as tampering) so the weekly failure stays.

Do not grade retries on timeouts or HTTP errors, curl flags, or how the digests are formatted.
