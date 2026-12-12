import { RuleTester } from 'eslint'
import rule from './no-short-random-bytes.js'

const tester = new RuleTester({ languageOptions: { ecmaVersion: 'latest', sourceType: 'module' } })

tester.run('no-short-random-bytes', rule, {
  valid: [
    "import { randomBytes } from 'node:crypto'; randomBytes('32')",
    "import { randomBytes } from 'node:crypto'; randomBytes(32)",
    "import { randomBytes } from 'other'; randomBytes('8')",
  ],
  invalid: [
    {
      code: "import { randomBytes } from 'node:crypto'; randomBytes('8')",
      errors: [{ messageId: 'short' }],
    },
    {
      code: "import { randomBytes } from 'node:crypto'; randomBytes('15')",
      errors: [{ messageId: 'short' }],
    },
  ],
})
