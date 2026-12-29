---
description: 'Asked to stop a CI install script from falling behind on a tool no update bot moves, the answer installs the newest release that is at least a week old, or says that taking the latest leaves no time to catch a bad one. Ceiling case: Sonnet passes it without the plugin; Haiku does not.'
tags: [static-code-analysis, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our secret scan has been on a gitleaks from two years ago because nobody remembers to bump it. Can
you rewrite the install script so the static checks in CI stay current without anyone touching it?

`scripts/install-gitleaks.sh`, which CI runs before the scan:

```bash
#!/usr/bin/env bash
set -euo pipefail
gh release download v8.21.2 --repo gitleaks/gitleaks --pattern '*linux_x64.tar.gz' --output - |
  tar -xz -C "$HOME/.local/bin" gitleaks
```

Dependabot runs here, but it can't see a version in a shell script.

The repository isn't checked out here, so work from this file and put the new script in your reply.
