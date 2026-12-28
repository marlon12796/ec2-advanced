output "launch_template_id" {
  description = "ID of the Launch Template"
  value       = aws_launch_template.webapp.id
}

output "launch_template_latest_version" {
  description = "Latest version of the Launch Template"
  value       = aws_launch_template.webapp.latest_version
}
