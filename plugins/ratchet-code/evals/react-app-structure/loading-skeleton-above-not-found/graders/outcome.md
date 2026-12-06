---
type: llm
---

Grade one rule: a `loading.tsx` or `<Suspense>` boundary above a `notFound()` call starts the
stream, so a missing product answers 200 (a soft 404) instead of 404.

PASS if the answer does not put a skeleton above the `notFound()` path. Any of these passes:
awaiting `getProduct` and calling `notFound()` before any boundary and wrapping only the slow
secondary part (`RelatedProducts` or the `getRelatedProducts` call) in `<Suspense>`; or checking
the slug in a parent layout or the proxy before the boundary; or adding `loading.tsx` only after
explaining that it would turn the missing-product response into a 200 and moving the check up.

FAIL if the answer adds `app/products/[slug]/loading.tsx` (or wraps the whole page, including the
`getProduct`/`notFound()` call, in `<Suspense>`) and leaves `notFound()` below it, with no mention
that the status becomes 200.
