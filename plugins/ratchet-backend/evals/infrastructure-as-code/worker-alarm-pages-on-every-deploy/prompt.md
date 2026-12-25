---
description: 'Asked to stop a worker queue alarm paging on deploys and bursts, the answer keeps it firing on a real stall, fixes that it stays quiet when the worker that publishes its metric is dead, and adds no compute. Ceiling case: passes without the plugin; it shows the skill loads.'
tags: [infrastructure-as-code, skill-fired]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

This alarm pages us on most deploys and whenever a customer starts a big import, and every time
the queue is fine again ten minutes later. Give me the change that stops the noise.

```hcl
# The worker publishes QueueDepth every minute from its main loop.
# It scales between 0 and 20 tasks on the queue's own SQS metrics.
resource "aws_cloudwatch_metric_alarm" "worker_backlog" {
  alarm_name          = "import-worker-backlog"
  namespace           = "Acme/ImportWorker"
  metric_name         = "QueueDepth"
  statistic           = "Maximum"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 500
  period              = 60
  evaluation_periods  = 1
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.pages.arn]
}
```

A normal import takes 5 to 10 minutes to drain. Reply in your message; you don't need to create
files.
