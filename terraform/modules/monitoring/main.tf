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
