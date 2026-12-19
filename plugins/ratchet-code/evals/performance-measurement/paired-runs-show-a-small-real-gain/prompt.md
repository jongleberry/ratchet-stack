---
description: 'Asked to settle a review where the before and after ranges overlap almost completely, but the runs were alternated in pairs and every pair is about 3 ms faster after, says the gain is real and judges it by the paired differences, not by whether the two ranges overlap.'
tags: [performance-measurement, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

My PR caches the compiled route table instead of rebuilding it per request. I benchmarked the
`/search` handler on a CI runner in one session, alternating builds: before, after, before,
after, 10 pairs, 2,000 requests each, p50 latency per run:

```
pair  before   after
 1    112.4    109.3
 2    118.9    115.8
 3    104.7    101.9
 4    121.3    118.2
 5    109.8    106.5
 6    115.2    112.4
 7    107.1    104.0
 8    119.6    116.5
 9    111.0    108.2
10    116.4    113.1
```

A reviewer says the before range (104.7 to 121.3) and the after range (101.9 to 118.2) overlap
almost completely, so it's noise and I shouldn't claim anything. I think it's about 3 ms faster.
Who's right, and what should the PR say? Reply in your message.
