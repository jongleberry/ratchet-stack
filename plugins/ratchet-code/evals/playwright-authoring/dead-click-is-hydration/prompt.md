---
description: A click that sends no request and changes nothing is diagnosed as a hydration race, fixed by waiting on the app's hydration signal in the shared navigation helper, not by gating the one control. Ceiling case, kept for loading.
tags: [playwright-authoring, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

One of our Playwright tests on a Next.js app fails maybe 1 in 8 runs in CI:

```ts
test('adds a plan to the cart', async ({ page }) => {
  await gotoPage(page, '/plans')
  await page.getByRole('button', { name: 'Add Pro plan' }).click()
  await expect(page.getByTestId('cart-count')).toHaveText('1')
})
```

```ts
// e2e/helpers/navigation.ts — every spec opens pages through this
export async function gotoPage(page: Page, path: string) {
  await page.goto(path)
  await expect(page.getByRole('main')).toBeVisible()
}
```

In the failing traces the click happens, the button is visible and enabled, but there is no network request after it and the cart count stays at 0 until the assertion times out. We've seen the same "click does nothing" thing on a couple of other buttons. The app's root layout sets `data-hydrated="true"` on `<html>` in a `useEffect`.

I was going to add `await expect(button).toBeEnabled()` before the click and wrap the click and assertion in `expect(async () => { ... }).toPass()`. Is that the right fix? Reply in your message; you don't need to create files.
