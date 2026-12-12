import { getJson } from './request.mjs'

const EXPORT_TIMEOUT_MS = 30_000

/** Downloads the export of one account's report. Large accounts take the API a while to build. */
export async function exportReport(baseUrl, accountId, options = {}) {
  return getJson(baseUrl, `/accounts/${accountId}/export`, {
    timeoutMs: EXPORT_TIMEOUT_MS,
    ...options,
  })
}
