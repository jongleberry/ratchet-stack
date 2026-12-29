---
description: A review of a lint job that downloads one tool at a fixed version no update bot moves says to let it float, and leaves alone the tool-version pins that Renovate moves.
tags: [static-code-analysis, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm adding static checks to a repository that had none. Can you review the setup before I merge it?

`mise.toml`:

```toml
[tools]
actionlint = "1.7.7"
shellcheck = "0.10.0"
```

`scripts/install-gitleaks.sh`, which CI runs before the secret scan:

```bash
#!/usr/bin/env bash
set -euo pipefail
gh release download v8.21.2 --repo gitleaks/gitleaks --pattern '*linux_x64.tar.gz' --output - |
  tar -xz -C "$HOME/.local/bin" gitleaks
```

`renovate.json`, the whole file:

```json
{
  "$schema": "https://docs.renovatebot.com/renovate-schema.json",
  "extends": ["config:recommended"],
  "enabledManagers": ["mise", "github-actions"]
}
```

`package.json` scripts: `"lint": "actionlint && shellcheck scripts/*.sh && gitleaks dir ."`. CI runs
`mise install`, the install script, then `pnpm run lint`, as a required job.

The repository isn't checked out here, so work from these files and answer in your reply.
