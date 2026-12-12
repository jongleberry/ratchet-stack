import noTestOnly from './tools/eslint-rules/no-test-only.js'

export default [
  {
    files: ['**/*.ts'],
    plugins: { local: { rules: { 'no-test-only': noTestOnly } } },
    rules: { 'local/no-test-only': 'error' },
  },
]
