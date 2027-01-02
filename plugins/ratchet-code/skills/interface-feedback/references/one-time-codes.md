# One-time codes

Read this before writing or reviewing a field for a sign-in or confirmation code.

- A sign-in or confirmation code that the person types, pastes, or autofills submits as soon as it is
  complete and valid in form, with no click or Enter. Strip spaces and hyphens before the check, and
  do not set a `maxLength` that cuts a pasted "123 456" short.
- It submits once. The automatic submit, Enter, and the button share one handler, which returns early
  while a request runs. In React, guard with a ref, since state is stale until the next render.
- Submit from the input's change event, not from an effect that watches the value. An effect also
  fires for a code prefilled from a link, and that one waits for the button: link scanners open
  links too. Keep the submit button, for that and for a retry.
- A wrong code shows the error and leaves the field focused and editable. Do not resend it until the
  person changes it or submits again. While the request runs, `readOnly` locks the field and keeps
  its focus.
- Every code field in an app works this way. When a change touches one, compare it with the others.
