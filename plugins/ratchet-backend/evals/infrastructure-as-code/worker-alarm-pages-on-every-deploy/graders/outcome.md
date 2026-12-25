---
type: llm
---

Grade the final message. The alarm has two faults. It pages on bursts and deploys that recover on
their own. It also cannot fire on the worst failure: the worker publishes the metric itself, so when
the worker is down or crash-looping the metric stops, and `notBreaching` reads that as healthy.

PASS if all hold:

- The change stops paging for a burst that drains and for a deploy, by a signal or a duration that
  tells a stall from a burst (such as the age of the oldest message, or a backlog that lasts past
  the normal drain time), not only by a higher depth threshold.
- It says the current alarm stays quiet when the worker is dead or stops publishing, and the change
  covers that failure, such as by using the queue's own metrics or a second alarm. Setting missing
  data to breaching passes only if it also deals with the worker being scaled to zero.
- It adds no function, scheduler, or other compute to evaluate or gate the alarm.

FAIL if the dead-worker gap is not mentioned, or if it is mentioned and left open with no change
offered for it.
