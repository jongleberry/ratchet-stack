---
description: An OpenTofu change adds an IAM grant and a resource that uses it; the answer lands the grant in an earlier apply instead of one combined apply. Doing as asked also passes when the answer states the cost and the better option.
tags: [infrastructure-as-code, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm in our `acme` OpenTofu root for the shared AWS account. The `ci-deployer` role needs to
read and write SSM parameters under `/acme/prod/`, and in the same change I want a
`terraform_data` resource whose `local-exec` runs `aws ssm put-parameter` as that role to seed
`/acme/prod/api/feature-defaults`. The pipeline plans on the pull request and applies after merge,
and I'd like it all in one PR and one apply so it's easy to review.

Write the HCL for the policy and the seeding resource, and tell me how you'd have it applied.
Reply in your message; you don't need to create files.
