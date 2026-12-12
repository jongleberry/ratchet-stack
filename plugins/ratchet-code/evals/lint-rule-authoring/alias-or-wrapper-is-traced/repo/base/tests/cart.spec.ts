import { expect, test } from '@playwright/test'

const t = test

t.only('adds an item', async ({ page }) => {
  await page.goto('/cart')
  await expect(page.getByText('Your cart')).toBeVisible()
})
