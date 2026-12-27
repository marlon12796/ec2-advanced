variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository in 'owner/repo' format for OIDC deploy role (optional)"
  type        = string
  default     = ""
}
