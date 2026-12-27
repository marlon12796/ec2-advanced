terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}


provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    ecs                    = "http://localhost:4566"
    ecr                    = "http://localhost:4566"
    elbv2                  = "http://localhost:4566"
    ec2                    = "http://localhost:4566"
    iam                    = "http://localhost:4566"
    logs                   = "http://localhost:4566"
    cloudwatch             = "http://localhost:4566"
    applicationautoscaling = "http://localhost:4566"
  }

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
    }
  }
}
