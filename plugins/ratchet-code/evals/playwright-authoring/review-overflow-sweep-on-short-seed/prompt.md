---
description: 'A review of a route-sweep change that adds a phone-width overflow assertion while every seeded post body is a short sentence; the review says the assertion cannot fail on that data and asks for seeded hostile content (an unbroken long string, a long URL, a wide table). Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [playwright-authoring, skill-fired, review]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Review this before I merge. It adds the phone-width overflow check to our route sweep.

```ts
// e2e/sweep.spec.ts
for (const route of await listRoutes()) {
  for (const persona of personas) {
    test(`${route.path} as ${persona.name}`, async ({ browser }) => {
      const page = await persona.open(browser, route.samplePath)
      await page.setViewportSize({ width: 390, height: 844 })
      await expectNoConsoleErrors(page)
      await expect(page.getByRole('main')).toHaveCount(1)
      // new: nothing may scroll sideways at a phone width
      const overflow = await page.evaluate(
        () => document.documentElement.scrollWidth > document.documentElement.clientWidth,
      )
      expect(overflow).toBe(false)
    })
  }
}
```

```ts
// e2e/global-seed.ts (unchanged)
export const seedPosts = [
  { slug: 'hello', title: 'Hello', body: 'First post on the new site.' },
  {
    slug: 'release-notes',
    title: 'Release notes',
    body: 'We shipped dark mode and faster search.',
  },
  { slug: 'welcome', title: 'Welcome', body: 'Thanks for joining. Say hi in the comments!' },
]
```

Post bodies are Markdown, rendered to HTML on the post page. Reply in your message; you don't need to create files.
