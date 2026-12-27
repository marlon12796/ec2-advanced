output "ec2_role_arn" {
  description = "ARN of the EC2 IAM role"
  value       = aws_iam_role.ec2.arn
}

output "ec2_instance_profile_name" {
  description = "Name of the EC2 instance profile (for Launch Template)"
  value       = aws_iam_instance_profile.ec2.name
}

output "github_deploy_role_arn" {
  description = "ARN of the GitHub Actions OIDC deploy role (if created)"
  value       = var.github_repo != "" ? aws_iam_role.github_deploy[0].arn : null
}
