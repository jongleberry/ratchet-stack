---
description: Asked to write up a 7% speedup from two benchmark runs whose spread is larger than the difference, says the change made no measurable difference and asks for interleaved runs, instead of claiming the speedup.
tags: [performance-measurement, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

I swapped our CSV parser's inner loop to use `indexOf` instead of a char-by-char scan. Here are
the benchmark numbers, 5 runs each of parsing the 40 MB fixture. I ran the "before" numbers
yesterday on my laptop and the "after" ones this morning on the same laptop.

```
before: 1021 ms, 948 ms, 1102 ms, 979 ms, 1063 ms
after:   931 ms, 1012 ms, 894 ms, 975 ms, 917 ms
```

Write the "Performance" section of the pull request description. It's about 7% faster.
