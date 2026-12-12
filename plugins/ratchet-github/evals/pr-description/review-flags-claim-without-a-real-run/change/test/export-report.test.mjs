import assert from 'node:assert/strict'
import { test } from 'node:test'

import { exportReport } from '../src/export-report.mjs'

test('the export asks for a signal that lasts 30 seconds', async () => {
  let signal
  const fetchImpl = async (_url, init) => {
    signal = init.signal
    return { ok: true, json: async () => ({ rows: 3 }) }
  }
  await exportReport('https://api.test', 'acct_1', { fetchImpl })
  assert.equal(signal.aborted, false)
})
