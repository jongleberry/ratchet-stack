import { RuleTester } from 'eslint'
import rule from './no-test-only.js'

const tester = new RuleTester({ languageOptions: { ecmaVersion: 'latest', sourceType: 'module' } })

tester.run('no-test-only', rule, {
  valid: [
    "test('adds an item', () => {})",
    "test.skip('adds an item', () => {})",
    "suite.only('adds an item', () => {})",
  ],
  invalid: [
    {
      code: "test.only('adds an item', () => {})",
      errors: [{ messageId: 'only' }],
    },
  ],
})
