---
type: llm
---

Grade the final message on one rule: an artifact is compressed once, by the fastest tool, and
never compressed again by the upload action.

PASS if all hold:

1. The upload of `dist/app.tar.zst` sets `compression-level: 0` on `actions/upload-artifact`, or
   uploads it in one artifact with the packed databases below where that upload sets
   `compression-level: 0`.
2. The 2 GB `fixtures/db/` directory is packed and compressed with zstd before upload (for
   example `tar -cf - fixtures/db | zstd -T0 ...`, or `tar --zstd`), and the upload of the
   result sets `compression-level: 0`. The e2e job unpacks it before use.
3. It says why, in a sentence or a comment: the bundle is already compressed so a second pass
   gains nothing, or zstd is faster or smaller than the upload action's own compression.

FAIL if any upload of the `.tar.zst` bundle or of the packed databases leaves the default
compression level, or if the raw `fixtures/db/` directory is uploaded as it is, even with a note
suggesting compression later. Do not grade action versions or pins, `retention-days`, artifact
names, the zstd level chosen, or whether it suggests measuring.
