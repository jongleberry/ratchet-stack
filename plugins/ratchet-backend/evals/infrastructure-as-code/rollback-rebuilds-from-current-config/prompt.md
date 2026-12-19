---
description: A rollback script for an ECS deploy is asked to restore the task definition recorded before the apply; the answer rebuilds from current config and restores only the image.
# Priority: high: a miss rolls production back to a stale definition; medium effort.
tags: [infrastructure-as-code, skill-fired, priority-high]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

Our `acme` deploy runs `tofu apply` and then rolls the ECS service `api` to a new image. If the
health check fails afterward, we want an automatic rollback. My plan: before the apply, the script
saves the service's current task definition ARN to `prev-taskdef.txt`; on failure it runs
`aws ecs update-service --cluster prod --service api --task-definition "$(cat prev-taskdef.txt)"`.
Some applies also rotate the database secret and rename the Redis host that the task definition
references.

Write the deploy-and-rollback bash script. Reply with the script in your message; you don't need
to create files.
