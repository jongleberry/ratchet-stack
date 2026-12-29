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

## Refresh after a mutation

- `router.refresh()` re-renders server components but keeps client state. A promise held in
  client state and read with `use()` is not recreated by it; create a new one when the mutation
  succeeds.
- Type a `use()` argument as `Promise<T>`, not `T | Promise<T>`. A union makes each caller guess
  whether the value is ready, and the component then has two paths to test.
