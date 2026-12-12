import assert from 'node:assert/strict'
import { test } from 'node:test'

import { getJson } from '../src/request.mjs'

test('returns the parsed body', async () => {
  const fetchImpl = async () => ({ ok: true, json: async () => ({ rows: 3 }) })
  assert.deepEqual(await getJson('https://api.test', '/x', { fetchImpl }), { rows: 3 })
})

test('throws on a failed response', async () => {
  const fetchImpl = async () => ({ ok: false, status: 502 })
  await assert.rejects(getJson('https://api.test', '/x', { fetchImpl }), /failed with 502/)
})
