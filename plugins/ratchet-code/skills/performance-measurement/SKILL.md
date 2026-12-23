---
name: performance-measurement
description: You must load this before you answer or act when asked to make code, an endpoint, or a job faster or lighter, to cache something because it is slow, to benchmark or profile it, or to claim or check a speedup in a pull request or report. Measure before changing, profile to find where the time goes, alternate before and after runs, and claim only a difference larger than its uncertainty.
---

# Performance measurement

Read every applicable `AGENTS.md` first. Repository-local policy overrides these defaults.

A performance change is worth what its measurement shows. For a PostgreSQL query, use
`ratchet-backend:postgres-node-performance-tuning`; this skill covers measuring any code.

## Before changing anything

- State the question: which operation, which metric (p50 and p95 latency, throughput, peak
  memory), on what workload, and what result would be good enough.
- Measure the current code on that workload first. Without a baseline, an "improvement" is a
  guess.
- Profile before you optimize. Change the code at the top of the profile; time spent elsewhere
  cannot be saved there.

## Benchmarking

- Use the input sizes and shapes production sees, not a toy input that fits in cache.
- Run the build and mode production runs: no debug build, dev server, or attached profiler in
  the timed run.
- Warm up, then run enough iterations to see the spread. Report the median and the spread (an
  interquartile range or min and max), not one run or a mean alone.
- In a micro-benchmark, use each result, so the compiler or the JIT cannot remove the work.
- Compare before and after on the same machine in the same session, alternating the two, so
  load and thermal changes hit both. Numbers from different days or machines do not compare.

## Claiming a result

- Judge a difference by its own uncertainty, not by whether the before and after ranges overlap.
  With runs alternated in pairs, take the difference within each pair and report its median and
  range, or an interval on it: drift between pairs widens both ranges but cancels within a pair.
  Claim a speedup only when that interval leaves out zero. When it does not, say the change made
  no measurable difference, or measure more.
- Report the workload, the environment, the command, both sets of numbers, and their spread, so
  a reviewer can rerun it.
- A faster benchmark is not a faster product. Where production metrics exist, say which one
  should move, and check it after the deploy.
- Keep a change that makes code harder to read only when the measured gain justifies it.
