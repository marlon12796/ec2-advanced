variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "asg_name" {
  description = "Name of the Auto Scaling Group"
  type        = string
}

variable "cw_agent_config_path" {
  description = "Path to cloudwatch-agent-config.json (optional)"
  type        = string
  default     = ""
}

variable "alert_email" {
  description = "Email address for SNS high-CPU alerts (optional)"
  type        = string
  default     = ""
}

variable "alb_arn_suffix" {
  description = "ARN suffix of the ALB for CloudWatch RequestCount widget"
  type        = string
  default     = ""
}
variable "dashboard_json_path" {
  description = "Path to exported CloudWatch dashboard JSON (optional)"
  type        = string
  default     = ""
}
