# Command-line tools

Read when writing or reviewing a program that people or agents run from a shell, such as a
package with a `bin` entry. The rules hold in any language, Rust included.

Agents discover a tool by running `--help`, and a bug report is only useful with the exact
version, so every CLI answers both before it does anything else.

- `--help` and `-h` print usage, the subcommands, and the options, then exit 0. Each subcommand
  answers `--help` too.
- `--version` prints the version and exits 0. Read it from the package metadata (the `version`
  in `package.json`, or `CARGO_PKG_VERSION` in Rust), so the release bump is the only edit. A
  version string typed into the source drifts from the published one.
- Both work with no network, no credentials, and no config file, and change nothing on disk. A
  person or an agent can then probe the tool safely, including before it is set up.
- An unknown flag or subcommand prints a one-line error to stderr that points to `--help`, and
  exits non-zero. Do not ignore it or fall back to a default action.

```js
import { readFileSync } from 'node:fs'
// From bin/cli.js; match the path to the built entrypoint's depth below package.json.
const { version } = JSON.parse(readFileSync(new URL('../package.json', import.meta.url), 'utf8'))
```

`parseArgs` from `node:util` handles flags with no dependency. Check `--help` and `--version`
before reading config or opening a connection.
