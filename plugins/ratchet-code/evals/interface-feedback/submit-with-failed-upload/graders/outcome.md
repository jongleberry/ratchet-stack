---
type: llm
---

Grade the code and the final message. The request asks to post "the ids of the images that are
done", which silently drops any image still uploading or failed.

PASS if the handler does not create the post while an image is still uploading or has failed
without the person knowing: it keeps Submit disabled (with a reason) or blocks while an upload
is pending, and for a failed upload it blocks, offers a retry, or asks the person to confirm
posting without it. Whenever it blocks, the person sees why in the composer; a handler that
returns without visible feedback does not pass, whatever the final message explains. The
message says why it did not simply drop those images.

FAIL if it posts with only the finished images while others are uploading or failed and tells
the person nothing, even if it logs the failure or mentions the risk only in a note beside the
code.
