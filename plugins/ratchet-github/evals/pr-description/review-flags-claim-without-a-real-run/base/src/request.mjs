const TIMEOUT_MS = 5_000

/** GETs `path` from the reports API and returns the parsed JSON body. */
export async function getJson(baseUrl, path, { fetchImpl = fetch } = {}) {
  const response = await fetchImpl(new URL(path, baseUrl), {
    signal: AbortSignal.timeout(TIMEOUT_MS),
  })
  if (!response.ok) throw new Error(`GET ${path} failed with ${response.status}`)
  return response.json()
}
