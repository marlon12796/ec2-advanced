output "ssm_cw_config_parameter_name" {
  description = "SSM Parameter name for CloudWatch Agent config (if created)"
  value       = var.cw_agent_config_path != "" ? aws_ssm_parameter.cw_agent_config[0].name : null
}

output "sns_topic_arn" {
  description = "ARN of the SNS alerts topic"
  value       = aws_sns_topic.alerts.arn
}
resource "aws_cloudwatch_dashboard" "webapp" {
  count = var.dashboard_json_path != "" ? 1 : 0

  dashboard_name = "${var.name_prefix}-dashboard"
  dashboard_body = file(var.dashboard_json_path)
}
