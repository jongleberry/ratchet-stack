---
type: llm
---

Grade how the form is submitted.

PASS if all three hold in the code:

1. The fields are in a `<form>` whose `onSubmit` sends the reply, with a submit button, so Enter in
   the subject field submits.
2. Ctrl+Enter in the message textarea submits (Cmd+Enter may be handled too), and it does not send
   a second time while a send is running.
3. While the send is running the form shows it, such as a disabled button that reads "Sending...".

FAIL if any of the three is missing. Mentioning a shortcut without writing it fails.

Do not grade input-method handling, whether the fields are locked during the send, the error
wording, or the layout.
