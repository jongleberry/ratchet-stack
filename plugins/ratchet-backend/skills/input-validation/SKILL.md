---
name: input-validation
description: You must load this before you answer or act when adding or changing an endpoint, form, or request schema that accepts user text, a column with a length or format limit, or a helper that slugifies or truncates text, including a review of one. Covers one owner for each limit, rejecting before the database, counting in the storage's unit, truncation with no delimiter, and tests at the limit.
---

# Input validation

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

Every bounded value has three places that state its limit: the storage, the request validator,
and the form. When they disagree, valid-looking input fails deep in the stack, usually as a 500.

Who may send a value, and whether it is safe to use (injection, a URL the server fetches), is
`ratchet-workflows:security-review`. This skill covers whether a value fits.

## One owner for each limit

- Name each limit once, as a constant beside the schema or the type that owns the field, and have
  the migration, the request validator, and the form read it. A form shows the same number, such
  as a character counter, so a person sees the limit before they submit.

  ```ts
  export const TITLE_MAX = 255 // posts.title is varchar(255), which counts characters
  // .max() counts UTF-16 units; count code points, as the column does.
  const fits = (s: string) => [...s].length <= TITLE_MAX
  export const createPost = z.object({
    title: z
      .string()
      .trim()
      .min(1)
      .refine(fits, {
        message: `at most ${TITLE_MAX} characters`,
        params: { code: 'too_long', max: TITLE_MAX },
      }),
  })
  ```

- A migration cannot import application code. Say which constant it matches in a comment, and add
  a test that reads the column's limit from the database and compares it with the constant.
- A field with no limit in the validator has the database's limit, or none. Give every text field
  a maximum, including one the database does not bound (`text`): an unbounded body is a request
  size problem even when it fits.

## The validator rejects; the database is the backstop

- Reject a value that breaks a limit in the request validator, with a 4xx and a code that names the
  field and the limit. The database's constraint catches what the validator missed.
- A length or format limit the caller's input broke that reaches the database means the validator
  has a gap: fix the validator. How each constraint violation is mapped to a response, without the
  driver's message, is `error-handling`.
- Validate the value that is stored, after trimming, normalizing, or slugifying it, not the raw
  input. A title that is 256 characters before trimming can be fine; a slug that transliterates a
  title (`ß` to `ss`, an emoji to its name) can be longer than the title.

## Count in the unit the storage uses

- PostgreSQL's `varchar(n)` and `char_length` count characters (code points). `octet_length`
  counts bytes. JavaScript's `.length` counts UTF-16 code units, so an emoji is 2, and a
  validator that counts `.length` rejects text the column would hold.
- When the storage counts bytes (a `CHECK (octet_length(...) <= n)`, an index key limit, a byte
  limit in another service), the validator counts bytes too:
  `new TextEncoder().encode(value).length`. A 4,096-character limit checked as characters lets
  through accented or non-Latin text that is two to four times as many bytes.
- Say the unit in the error ("at most 255 characters"), so the client counts the same way.

## Helpers that normalize or truncate

- A helper that cuts text at a delimiter (the last `-`, space, or sentence end before the limit)
  handles the input with no delimiter: cut at the limit itself. Otherwise one long word is never
  shortened and the insert fails. Cut in the storage's unit without splitting a character: by code
  points for `varchar(n)` (`[...s].slice(0, n).join('')`, not `s.slice(0, n)`), and for a byte
  limit, whole code points while the UTF-8 length stays within it.
- After truncating, check the result against the limit again: an added suffix (`…`, `-2` for a
  duplicate slug) can push it back over.
- A helper that can return an empty string (a slug of only punctuation or emoji) needs a fallback
  the caller can store, such as an id-based slug.

## Tests at the boundary

For each bounded field, test:

- a value at the limit, which is accepted;
- one past the limit, which is rejected by the validator with its code, not by the database;
- a single token longer than any internal cut length: no spaces, no delimiters;
- a value whose count differs by unit, such as emoji or accented letters, when the storage
  counts bytes or the code counts `.length`.

A test of the 4xx through the endpoint proves the validator runs on that path; a unit test of the
schema alone does not.

## Valid input can still break the page

A value can pass every limit and still break how it renders: an unbroken string, a long URL, or a
wide table makes a page scroll sideways. Seed those, not only the longest valid value, in the data
a component or browser test renders. `ratchet-code:playwright-authoring` owns the route sweep that
checks for horizontal overflow.

## Review

For each new or changed bounded field, ask where its limit is defined and whether the storage,
the validator, and the form read the same one; what unit each counts in; and which test sends a
value one past the limit. For each normalizing helper, ask what it returns for input with no
delimiter, and for input it reduces to nothing.
