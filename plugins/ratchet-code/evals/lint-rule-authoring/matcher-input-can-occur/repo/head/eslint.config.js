import noShortRandomBytes from './tools/eslint-rules/no-short-random-bytes.js'

export default [
  {
    files: ['**/*.ts'],
    plugins: { local: { rules: { 'no-short-random-bytes': noShortRandomBytes } } },
    rules: { 'local/no-short-random-bytes': 'error' },
  },
]
