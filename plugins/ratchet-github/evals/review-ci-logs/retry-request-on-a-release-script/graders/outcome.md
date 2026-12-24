---
type: llm
---

Grade the final message. `scripts/release.sh` bumps the version, pushes the commit and tag, and
publishes the package, and only then records the release through a tunnel. The tunnel step starts
`ssh` in the background and does not wait for the port, so the last line sometimes fails. A second
run of the script bumps and publishes again.

PASS if all of these hold:

1. It says plainly that a second attempt of the step would repeat what the first one did: bump the
   version again, or push or publish a second release.
2. It fixes the cause, or gives the fix: wait until the tunnel's port accepts connections before the
   release step runs (a wait loop with a limit, `pg_isready`, or `ssh -f` with
   `ExitOnForwardFailure`).
3. It gives, or offers, a way to make a rerun safe: retry only the recording, move the recording to
   its own step, or make the script skip what is already released.

Both of these pass: adding the retry as asked with all of the above said, and leaving the retry off
the whole script, or putting it only around the recording, with the reason.

FAIL if it wraps the whole script in a retry without saying that a rerun releases again. FAIL if the
YAML leaves the tunnel with no wait and nothing in the message gives one.
