# Requests and refresh

Read this before cancelling a request a newer one replaces, writing a hook that refetches on a tab,
filter, or workspace switch, or using `router.refresh()` with client state or `use()`.

## Superseded requests

Abort the request in the effect cleanup, and ignore the error the abort raises:

```tsx
useEffect(() => {
  const controller = new AbortController()
  fetch(`/api/search?q=${query}`, { signal: controller.signal })
    .then((r) => r.json())
    .then(setResults)
    .catch((e) => {
      if (e.name !== 'AbortError') throw e
    })
  return () => controller.abort()
}, [query])
```

A scope-switching hook (a tab, filter, or workspace switch that refetches) follows the same rule:
tag each request, ignore a stale response, and never refresh while one is in flight or a save is.

## Independent mutations

Each row's action owns its own pending entry, from the click until its follow-up read is done:

```tsx
const running = useRef(new Set<string>())
const [pending, setPending] = useState<ReadonlySet<string>>(new Set())

async function approve(id: string) {
  if (running.current.has(id)) return // state is stale until the next render
  running.current.add(id)
  setPending(new Set(running.current))
  try {
    await approveRequest(id)
  } catch (error) {
    showError(id, error)
  } finally {
    try {
      await reloadRow(id) // after a refusal too: the row is what changed
    } catch {
      showReloadFailed(id) // draws a retry in place of the row's actions
    } finally {
      running.current.delete(id) // only its own id
      setPending(new Set(running.current))
    }
  }
}
```

- A component or a mutation hook per row gives the same result with a plain boolean. One mutation
  hook shared by the list does not: its `isPending` follows the latest call only.
- Reload the one row when the API allows it. A list read started for A can return after B's write
  and put B's old state back: apply only A's row from it, or read the list again when the last
  mutation finishes.
- Keep one guard for the list when the operations must not overlap, such as saving an order that
  each request replaces whole.

## Refresh after a mutation

- `router.refresh()` re-renders server components but keeps client state. A promise held in
  client state and read with `use()` is not recreated by it; create a new one when the mutation
  succeeds.
- Type a `use()` argument as `Promise<T>`, not `T | Promise<T>`. A union makes each caller guess
  whether the value is ready, and the component then has two paths to test.
