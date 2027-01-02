# Every copy on screen

Read this before writing or reviewing an action that creates, changes, or removes something the page
may show in more than one place.

One record is often on screen several times: its row, the detail beside it, a count in a tab or a
badge, a sidebar, a picker in an open dialog, another list with a different filter. The action's own
component updates, and the others keep saying the old thing until a reload.

## Find the copies

- Search for every query, cache key, and store that holds the record, or is computed from it. Search
  by the endpoint and the type, not only by the component in the diff.
- Include what the record moves between: archiving takes it out of one list and puts it in another.
- Include the numbers: a total, an unread badge, a tab's count, "3 of 5 used".
- Include pages kept in a client cache. Going back shows the old list without asking the server.

## Update them

- Give the action one owner that names what it makes stale, such as one mutation function. A list of
  refetches copied to each button misses the copy added later.
- Refetch by default. Edit a cached copy by hand only when the response holds the complete new value.
  A count is rarely in it, and adding one on the client drifts when another person acts too.
- A filtered or sorted list is refetched, not patched: the changed record may no longer belong in it,
  or not in that place.
- When an update shown before the reply is refused, put every copy back, not only the row.
- When one refetch fails, the write still succeeded. Say that this part is out of date and offer to
  load it again.

## Check it

With the list, the detail, and the count on screen together, do the action once and read all of them
without a reload. Then go back to the page before.
