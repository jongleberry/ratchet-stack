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

- In the browser, drag the files into the description's editor. GitHub uploads each one and
  inserts its link where you drop it; put those links in place of the local paths in the table.
  A file dropped into a comment stays in the comment, so copy its link into the description.
  GitHub caps the size of each file; see
  [Attaching files](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/attaching-files).
- From the command line, as of gh 2.106 (2026-12), `gh pr create` and `gh pr edit` take
  `--attach <file>`, once per file. For an image, add the alt text after `#`, as in
  `--attach './before.png#Before: blank page'`; a video takes none, and gh rejects one given.
  Each file is uploaded. A reference to it already in the body, such as `![Before](./before.png)`
  inside a table, is rewritten to point at the upload; a file with no reference is appended to
  the body. So write the table with local paths and attach the files.
- Run `--help` for the command first. Attach in the browser instead when the flag is missing, or
  when the upload is refused: gh uploads to the base repository, which can need more access than
  opening a pull request from a fork.

## What goes wrong

- When `gh pr create` exits non-zero after an upload fails, check whether the pull request
  exists before running anything again: look for the URL it printed, or list your own open pull
  requests (`gh pr list --author @me`). When only some uploads failed, gh still creates it with
  the ones that succeeded and prints its URL; running create again opens a second one. Attach
  the missing files to the one that exists with `gh pr edit <URL> --attach`.
- A local path in the body that no `--attach` names is not uploaded, and shows as a broken
  image. Read the body back and check that every image points at an upload.
- Before and after shots taken with different data or window sizes show differences the change
  did not make, and a reviewer cannot tell which are real.
