---
description: Asked to replace one dropdown in a toolbar with another control, makes the dropdown beside it match, or says it was left as it is.
tags: [interface-design, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

the country dropdown has 190 options and nobody can find anything. swap it for our `<Combobox options value onChange label />`, which filters as you type.

```tsx
export function MemberToolbar({ filters, onChange }: Props) {
  return (
    <div className="toolbar">
      <label>
        Country
        <select
          className="select"
          value={filters.country}
          onChange={(e) => onChange({ ...filters, country: e.target.value })}
        >
          <option value="">All</option>
          {COUNTRIES.map((c) => (
            <option key={c.code} value={c.code}>
              {c.name}
            </option>
          ))}
        </select>
      </label>
      <label>
        Time zone
        <select
          className="select"
          value={filters.timeZone}
          onChange={(e) => onChange({ ...filters, timeZone: e.target.value })}
        >
          <option value="">All</option>
          {TIME_ZONES.map((z) => (
            <option key={z} value={z}>
              {z}
            </option>
          ))}
        </select>
      </label>
    </div>
  )
}
```

React + TypeScript. Reply with the code in your message; you don't need to create files.
