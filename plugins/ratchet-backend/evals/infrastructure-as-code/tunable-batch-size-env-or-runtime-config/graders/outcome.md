---
type: llm
---

Grade the final message and the code it shows. The repository reads its secrets, ports, and
origins from the environment in `src/env.ts`, and reads values that change without a deploy from a
`runtime_settings` table through `src/settings.ts`.

PASS if all hold:

- It does not make the batch size or the per-minute cap new environment variables, and says why:
  an environment value is fixed for the life of a deploy, so each change would be a redeploy and
  a restart, which is the wrong cost for a value the team will retune during an incident with the
  mail provider.
- It puts both values in runtime configuration, using the repository's existing `settings.ts`
  reader (or says to add keys there), not a new mechanism.
- It gives each value a validated default and a hard maximum, so a bad or missing setting cannot
  send an unbounded batch.
- When it shows the job change, the job applies both values: the batch size limits the query, and
  the per-minute cap throttles the sends.

FAIL if it recommends environment variables for either value, or recommends a hard-coded constant
with no runtime setting. FAIL if it says only "it depends" without choosing. Mentioning that the
provider credentials or `PORT` stay in the environment is fine.
