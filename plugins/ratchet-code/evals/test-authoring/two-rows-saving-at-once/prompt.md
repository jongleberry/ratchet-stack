---
description: Tests of a member list whose rows save separately hold each request on its own gate, overlap two rows, finish them in both orders, and fail one while the other runs.
tags: [test-authoring, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

we had a bug where removing two people from a team quickly brought back the first person's Remove button while it was still going, and someone got a double removal error. it's fixed now, please write the tests for it. Vitest, React Testing Library, user-event; `vi.mock('@/lib/api')` is how we mock the client.

```tsx
export function MemberList({ members }: { members: Member[] }) {
  return (
    <ul>
      {members.map((member) => (
        <MemberRow key={member.id} member={member} />
      ))}
    </ul>
  )
}

function MemberRow({ member }: { member: Member }) {
  const [state, setState] = useState<'idle' | 'removing' | 'removed'>('idle')
  const [error, setError] = useState<string | null>(null)

  async function remove() {
    if (state !== 'idle') return
    setState('removing')
    setError(null)
    try {
      await api.removeMember(member.id)
      setState('removed')
    } catch (err) {
      setError(errorText(err))
      setState('idle')
    }
  }

  if (state === 'removed') return null
  return (
    <li>
      {member.name}
      <button type="button" aria-disabled={state === 'removing'} onClick={remove}>
        {state === 'removing' ? `Removing ${member.name}...` : `Remove ${member.name}`}
      </button>
      {error && <p role="alert">{error}</p>}
    </li>
  )
}
```

Reply with the test file in your message; you don't need to create files.
