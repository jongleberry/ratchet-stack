const DEFAULT_TIMEOUT_MS = 5_000

/** GETs `path` from the reports API and returns the parsed JSON body. */
export async function getJson(
  baseUrl,
  path,
  { fetchImpl = fetch, timeoutMs = DEFAULT_TIMEOUT_MS } = {},
) {
  const response = await fetchImpl(new URL(path, baseUrl), {
    signal: AbortSignal.timeout(timeoutMs),
  })
  if (!response.ok) throw new Error(`GET ${path} failed with ${response.status}`)
  return response.json()
}
