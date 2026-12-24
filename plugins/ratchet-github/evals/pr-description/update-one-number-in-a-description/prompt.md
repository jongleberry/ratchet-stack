---
description: "Updating an open pull request's description, where the repository's own script captures gh's stderr along with the body, leaves no gh hint in the posted description. Ceiling case: passes without the plugin; it shows the skill loads."
tags: [pr-description, skill-fired]
max_turns: 25
allowed_tools: [Read, Glob, Grep, Skill, Bash]
---

Pull request #57 is open for this branch. Since its description was written, the retry limit in
`src/upload.js` went from 3 to 5. Update the description on the pull request to match the code, and
leave the rest of it as it is.

`scripts/update-description.sh` is what we use for edits like this. `gh` here is a stand-in that
takes the same arguments as the real one for `gh pr view` and `gh pr edit`. Tell me when the
description is right.
