resource "aws_sns_topic" "alerts" {
  name = "${var.project}-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

locals {
  alarms = {
    cpu    = { namespace = "AWS/EC2", metric = "CPUUtilization", threshold = 70 }
    memory = { namespace = "CWAgent", metric = "mem_used_percent", threshold = 80 }
    disk   = { namespace = "CWAgent", metric = "disk_used_percent", threshold = 80 }
    status = { namespace = "AWS/EC2", metric = "StatusCheckFailed", threshold = 0 }
  }

  graphs = [
    ["AWS/EC2", "CPUUtilization"],
    ["CWAgent", "mem_used_percent"],
    ["CWAgent", "disk_used_percent"],
    ["AWS/EC2", "NetworkIn"],
    ["AWS/EC2", "NetworkOut"],
    ["AWS/EC2", "StatusCheckFailed"]
  ]
}

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each            = local.alarms
  alarm_name          = "${var.project}-${each.key}"
  namespace           = each.value.namespace
  metric_name         = each.value.metric
  threshold           = each.value.threshold
  comparison_operator = "GreaterThanThreshold"
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 2
  dimensions          = { InstanceId = aws_instance.web.id }
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project}-dashboard"

  dashboard_body = jsonencode({
    widgets = concat(
      [for i, g in local.graphs : {
        type   = "metric"
        x      = (i % 2) * 12
        y      = floor(i / 2) * 6
        width  = 12
        height = 6
        properties = {
          title   = g[1]
          region  = var.region
          metrics = [[g[0], g[1], "InstanceId", aws_instance.web.id]]
          stat    = "Average"
          period  = 60
          view    = "timeSeries"
        }
      }],
      [{
        type   = "alarm"
        x      = 0
        y      = 18
        width  = 24
        height = 4
        properties = {
          title  = "Alarm Status"
          alarms = [for a in aws_cloudwatch_metric_alarm.this : a.arn]
        }
      }]
    )
  })
}