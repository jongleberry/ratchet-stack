import { getJson } from './request.mjs'

/** Downloads the export of one account's report. Large accounts take the API a while to build. */
export async function exportReport(baseUrl, accountId, options) {
  return getJson(baseUrl, `/accounts/${accountId}/export`, options)
}
