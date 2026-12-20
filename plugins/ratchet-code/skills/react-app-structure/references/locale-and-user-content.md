# Locale and user content

Read this before formatting a date or number, or rendering text or an image a user supplied.

## Locale and language

- Format a date or number with an explicit locale and time zone, the ones the interface uses.
  `toLocaleDateString()` with no locale uses the runtime's default, so the server render and the
  browser disagree and hydration fails or the text flickers.
- Text a user wrote, shown beside interface text in another language, carries its own `lang`.
  When its language is unknown, set `lang=""` and `dir="auto"`; with no `lang` it inherits the
  page's. Screen readers pick the voice and browsers pick hyphenation and direction from it.

## User-supplied images

Serve an image URL a user supplied through an image proxy the app controls. Rendering it directly
sends each viewer's IP address and user agent to a host the uploader chose, lets that host change
the content after review, and can mix insecure content into the page.
