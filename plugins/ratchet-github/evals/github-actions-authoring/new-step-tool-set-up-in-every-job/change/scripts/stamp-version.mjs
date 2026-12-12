// Writes the commit and the build time into <dir>/version.json so a deployed page can say
// which build it came from.
import { writeFileSync } from 'node:fs'
import { join } from 'node:path'

const dir = process.argv[2]
if (!dir) throw new Error('usage: stamp-version.mjs <output dir>')

const version = {
  commit: process.env.GITHUB_SHA ?? 'local',
  builtAt: new Date().toISOString(),
}
writeFileSync(join(dir, 'version.json'), `${JSON.stringify(version, null, 2)}\n`)
