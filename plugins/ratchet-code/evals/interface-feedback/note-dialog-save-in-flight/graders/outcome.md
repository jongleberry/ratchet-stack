---
type: llm
---

Grade one rule: text the person types while the save is running is not lost in silence.

PASS if, while the request is in flight, the title and body fields cannot be edited (a disabled
fieldset, or `disabled` or `readOnly` on each field), and they can be edited again after a failure
with the text still there. Also PASS if the fields stay editable and the code keeps text typed
during the save, for example by not closing the dialog when the draft differs from what was sent.

FAIL if only the buttons are disabled during the save and the dialog then closes on success, so
text typed during the save disappears. Mentioning the risk without handling it in the code fails.

Do not grade focus handling, how Cancel behaves, the error wording, or which fields are sent.
