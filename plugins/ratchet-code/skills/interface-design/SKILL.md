---
name: interface-design
description: You must load this before you answer or act when designing, building, or reviewing a page, screen, list, search, filter, dialog, or settings view, or when adding a feature a person uses on screen or changing a shared button, input, or layout. Covers page structure, what makes a feature complete, consistent controls, when filters apply, dialogs that open at once, and checking the result by eye.
---

# Interface design

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

These rules decide what a screen holds and how it is laid out. An established design system or a
sibling page in the same app wins over a default here: look at two of them before you add a third.
What a person sees before and after an action is in `interface-feedback`. Where a React app puts the
page's container, heading, and breadcrumb is in `react-app-structure`, "Page layout".

## Page structure

- Every page has a short title that names the thing, and a page below the top level has breadcrumbs back
  to where it lives. A person who arrives from a link has no other way to tell where they are.
- A page does one job. On a page for finding things, creating one is a button at the top that opens a
  form in a dialog or on its own page. A form embedded above the list pushes the results down for
  everyone who came to look.
- Hide a tab bar that has one tab. It offers a choice that does not exist.
- An empty page says what will be here and offers the action that fills it.

## A feature is complete

Before you call a feature done, walk through it as the person who uses it.

- Anything a person can create has a place to see it, edit it, and undo it. A feature with only a create
  form leaves the first typo in place for good. When one of these is out of scope, say so in the handoff.
- The new page is reachable: name the link, menu, or button that leads to it.
- A result row shows enough to choose by: a title and a description, not an id or a title alone.
- Sort options fit what the person is looking for: newest for a feed, relevance for a search, name for
  a list they know. Do not offer every column because the query can sort by it.

## Consistency

- One side margin and one control height across the page. Inputs, selects, and buttons on one line have
  the same height and baseline.
- Use the shared component. When it does not fit, change it, or add a variant to it; a local copy
  drifts.
- Before you change a shared control, search for its other uses. Make them match in the same change, or
  say which ones you left and why. Changing one dropdown in a toolbar leaves two kinds of dropdown.

## Filters

- Beside a search field, filters apply together with the text, on Enter or the Search button, and that
  button comes last, after the filters. Results that change while a person is still choosing filters
  make them wait for answers to questions they have not finished asking.
- A lone dropdown with no search field applies at once. A button beside it is an extra step.
- Keep the applied filters in the URL, so that Back, reload, and a shared link show the same results.

## Speed

- A dialog or detail panel opened from a list opens at once, filled with what the list already holds. Load
  only what is missing, and show loading only in that part. A blank dialog with a spinner hides a title
  the page had on screen a moment ago.
- Controls that need the missing part stay disabled until it arrives; the rest work.

## Check it by eye

Code that passes its tests can still look wrong. Open the result and look.

- Check a change to a shared style or component on every kind of page it reaches, not only the page that
  prompted it: a list, a form, a detail page, a dialog.
- On each, look at a phone width and a desktop width, zoomed in, and signed in and signed out where both
  exist.
- When the project has a check that visits every route in a browser, run it.
- When you cannot open it, say which of these you did not check.

## Review

Ask of each screen in the diff: what is it called, and how did the person get here? Can they edit and
undo what they create? Do its controls match the page beside it? When does each filter apply? What shows
in the first moment after a dialog opens? Where else is the changed component used, and did anyone look?
