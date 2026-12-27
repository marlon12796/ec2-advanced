locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

module "networking" {
  source = "../../modules/networking"

  name_prefix = local.name_prefix
  vpc_cidr    = var.vpc_cidr
}

module "security_groups" {
  source = "../../modules/security_groups"

  name_prefix = local.name_prefix
  vpc_id      = module.networking.vpc_id
}

module "iam" {
  source = "../../modules/iam"

  name_prefix = local.name_prefix
  github_repo = "marlon12796/ec2-advanced"
}
