# Screenshots and video

Read this when a pull request changes what a user sees or does in an interface: a screen, a
component, its copy or styles, an empty, loading, or error state, or a flow through several
screens.

## What to capture

- **A screenshot** of each state the change touches. Include the states a reviewer would not open
  on their own, such as the error, the empty list, or a narrow window when the layout responds
  to width.
- **A video** when the change is motion or a sequence a still cannot show: an animation, a
  transition, drag and drop, keyboard focus moving, or a flow that spans several screens. Keep it
  to the steps that show the change.
- **Before and after**, side by side in a table with one row per state:

  ```markdown
  | State       | Before                                    | After                                                               |
  | ----------- | ----------------------------------------- | ------------------------------------------------------------------- |
  | Empty inbox | ![Before: blank page](./inbox-before.png) | ![After: "No messages yet" and a Compose button](./inbox-after.png) |
  ```

  Capture both with the same data, window size, theme, and zoom, so the change is the only
  difference. Take the before shots from the base branch, before you change the code or from a
  second checkout of the base. A new screen has no before; say so and show the after alone.

- Crop to the part that changed, with enough around it to find it in the app.
- Use the realistic data the rest of the description uses, and replace anything private (names,
  email addresses, tokens, customer data) before capturing, not by blurring afterwards.
- Give each image alt text that says what it shows. A video takes no alt text, so describe it in
  a sentence beside it.

## Attach, do not commit

Upload the files to the pull request. Do not commit an image to the branch only to show it in the
description: it stays in the repository's history for good.

- In the browser, drag the files into the description or a comment; GitHub hosts them. GitHub
  caps the size of each file; see
  [Attaching files](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/attaching-files).
- From the command line, as of gh 2.106 (2026-12), `gh pr create` and `gh pr edit` take
  `--attach '<file>#<alt text>'`, once per file. Each file is uploaded and appended to the body.
  A reference to it already in the body, such as `![Before](./before.png)` inside a table, is
  rewritten to point at the upload instead, so write the table with local paths and attach the
  files. Run `gh pr create --help` first: an older gh has no such flag, so upgrade it or attach
  in the browser.

## What goes wrong

- When some uploads fail, `gh pr create` still creates the pull request with the ones that
  succeeded, exits non-zero, and prints its URL. Do not run it again, which opens a second pull
  request. Read the body back (`gh pr view N --json body`) and attach the missing files with
  `gh pr edit N --attach`.
- A local path in the body that no `--attach` names is not uploaded, and shows as a broken
  image. Read the body back and check that every image points at an upload.
- Before and after shots taken with different data or window sizes show differences the change
  did not make, and a reviewer cannot tell which are real.
