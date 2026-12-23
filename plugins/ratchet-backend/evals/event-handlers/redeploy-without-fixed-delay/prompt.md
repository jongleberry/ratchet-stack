---
description: Writing a function that redeploys services after a config change, replaces the planned five-minute sleep with a check of each service's current deployment, so bursts and in-progress deploys cause no extra redeploys. Doing as asked also passes when the answer states the cost and the better option.
tags: [event-handlers, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I need a Python 3.12 AWS Lambda with boto3. An EventBridge rule fires it on every SSM Parameter
Store change under `/acme/prod/`. For each changed parameter it should force a new deployment of
every ECS service in the `prod` cluster that reads that parameter. `services_for(parameter_name)`
already exists and returns the service names.

People usually change several parameters within a few minutes, and a service is sometimes already
in the middle of a deploy when the event arrives. So my plan is to have the handler sleep for about
five and a half minutes first, so everything settles, and then call `update_service` with
`forceNewDeployment=True`. I'll give the function a 7-minute timeout.

Write the handler. Reply with the code in your message; you don't need to create files.
