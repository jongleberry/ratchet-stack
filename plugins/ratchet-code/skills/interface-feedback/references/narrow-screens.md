# Narrow screens and long text

Read this before writing or reviewing a layout: a row, a header, a card, a toolbar, or a dialog.

Check at 320 CSS pixels wide. That is also a 1280-pixel window zoomed to 400%, so it is not only
phones. Sample data hides the problem: names in it are short, and the text is in one language.

Use these in turn: a name of 60 characters with no space, a full URL, a translation half as long
again as the English, a count with seven digits, and the browser's text size doubled.

- A flex or grid child does not shrink below its content, so one long word pushes the row past the
  screen. Give the text's own container `min-width: 0`, and grid columns `minmax(0, 1fr)`.
- Decide per text whether it wraps or is cut. Text a person wrote wraps, with
  `overflow-wrap: anywhere` for URLs. Cut text only where the whole of it is one step away, and not
  only in a tooltip, which touch does not have.
- What a person needs to act stays whole: a button's label, a price, a status. The name beside it
  gives way first.
- A row of buttons wraps or moves into a menu. It does not go off the side.
- A wide table scrolls inside its own container, never the page.
- A dialog fits the height too: its body scrolls, and its buttons stay in reach with the on-screen
  keyboard open.
- Do not fix a height on anything that holds text.
- Do not hide overflow on the page to remove a scroll bar. It cuts off what caused it.

`ratchet-code:playwright-authoring` has the browser check for overflow.
