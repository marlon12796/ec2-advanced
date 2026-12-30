# Application and bootstrap logs have separate retention policies.
resource "aws_cloudwatch_log_group" "application" {
  name              = "/webapp/application"
  retention_in_days = 30
  tags = {
    Name = "webapp-application-logs"
  }
}


resource "aws_cloudwatch_log_group" "user_data" {
  name              = "/webapp/user-data"
  retention_in_days = 7
  tags = {
    Name = "webapp-user-data-logs"
  }
}

# 1. SSM Parameter for CloudWatch Agent Config (optional, created when path is provided)
resource "aws_ssm_parameter" "cw_agent_config" {
  count = var.cw_agent_config_path != "" ? 1 : 0
  name  = "/${var.name_prefix}/cloudwatch-agent-config"
  type  = "String"
  value = file(var.cw_agent_config_path)
  tags = {
    Name = "${var.name_prefix}-cw-agent-config"
  }
}
# 2. SNS Topic + Email Subscription
resource "aws_sns_topic" "alerts" {
  name = "${var.name_prefix}-alerts"
  tags = {
    Name = "${var.name_prefix}-alerts"
  }
}
resource "aws_sns_topic_subscription" "email" {
  count     = var.alert_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}
# 3. CloudWatch High-CPU Alarm
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "${var.name_prefix}-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  period              = 60
  namespace           = "AWS/EC2"
  statistic           = "Average"
  threshold           = 70
  alarm_description   = "Triggers when average EC2 CPU exceeds 70%"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
  dimensions = {
    AutoScalingGroupName = var.asg_name
  }
}

# 4. CloudWatch Dashboard (dynamic IDs)
resource "aws_cloudwatch_dashboard" "webapp" {
  dashboard_name = "${var.name_prefix}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 8
        height = 6
        properties = {
          title   = "Memory Utilization (%)"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          stat    = "Average"
          period  = 60
          metrics = [["EC2MonitoredWebApp", "mem_used_percent", "AutoScalingGroupName", var.asg_name]]
        }
      },
      {
        type   = "metric"
        x      = 8
        y      = 0
        width  = 8
        height = 6
        properties = {
          title   = "ALB Request Count"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          stat    = "Sum"
          period  = 60
          metrics = var.alb_arn_suffix != "" ? [["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix]] : []
        }
      },
      {
        type   = "metric"
        x      = 16
        y      = 0
        width  = 8
        height = 6
        properties = {
          title   = "ASG Average CPU (%)"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          stat    = "Average"
          period  = 60
          metrics = [["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", var.asg_name]]
        }
      }
    ]
  })
}
