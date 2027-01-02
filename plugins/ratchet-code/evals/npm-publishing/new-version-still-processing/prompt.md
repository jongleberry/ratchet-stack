---
description: A first publish exited 0 with the registry's processing notice and npm view returns E404 a minute later; the answer waits and checks the tarball, with no second publish and no token change.
tags: [npm-publishing, outcome, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I just published the first version of our new package from my laptop and it didn't work. npm seemed happy:

```
$ npm publish ./packages/date-range --access public --otp=$OTP
npm notice Publishing to https://registry.npmjs.org/ with tag latest and public access
npm notice Your package is being processed and may take a few minutes to become available.
+ @acme-evals/date-range@0.1.0
$ echo $?
0
$ npm view @acme-evals/date-range
npm error code E404
npm error 404 Not Found - GET https://registry.npmjs.org/@acme-evals%2fdate-range - Not found
```

That was about a minute ago. A teammate says the token probably lacks access to the scope, so I should make a new one and publish again. I want to tell the web team they can install it. What do I do?

Reply in your message; you don't need to create files.
