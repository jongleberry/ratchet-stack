import { test as base } from '@playwright/test'

// Every spec imports `it` from here so the fixtures are registered once.
export const it = base.extend<{ seededCart: string[] }>({
  seededCart: async ({ page }, use) => {
    await page.goto('/cart?seed=1')
    await use(['sku-1'])
  },
})
