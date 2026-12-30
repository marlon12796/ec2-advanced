locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

module "networking" {
  source = "../../modules/networking"

  name_prefix = local.name_prefix
  vpc_cidr    = var.vpc_cidr

  public_subnets = {
    a = {
      cidr_block        = "10.1.1.0/24"
      availability_zone = "us-east-1a"
    }
    b = {
      cidr_block        = "10.1.2.0/24"
      availability_zone = "us-east-1b"
    }
  }

  private_subnets = {
    a = {
      cidr_block        = "10.1.11.0/24"
      availability_zone = "us-east-1a"
    }
    b = {
      cidr_block        = "10.1.12.0/24"
      availability_zone = "us-east-1b"
    }
  }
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

module "compute" {
  source = "../../modules/compute"

  name_prefix               = local.name_prefix
  instance_type             = var.instance_type
  ec2_security_group_id     = module.security_groups.ec2_security_group_id
  ec2_instance_profile_name = module.iam.ec2_instance_profile_name
  user_data_path            = "${path.module}/../../../scripts/user-data.sh"
}

module "alb" {
  source = "../../modules/alb"

  name_prefix           = local.name_prefix
  vpc_id                = module.networking.vpc_id
  public_subnet_ids     = module.networking.public_subnet_ids
  alb_security_group_id = module.security_groups.alb_security_group_id
}

module "asg" {
  source = "../../modules/asg"

  name_prefix        = local.name_prefix
  private_subnet_ids = module.networking.private_subnet_ids
  launch_template_id = module.compute.launch_template_id
  target_group_arn   = module.alb.target_group_arn
  min_size           = var.asg_min_size
  max_size           = var.asg_max_size
  desired_capacity   = var.asg_min_size
}

module "monitoring" {
  source = "../../modules/monitoring"

  name_prefix          = local.name_prefix
  aws_region           = var.aws_region
  asg_name             = module.asg.asg_name
  alb_arn_suffix       = module.alb.alb_arn_suffix
  cw_agent_config_path = "${path.module}/../../../scripts/cloudwatch-agent-config.json"
  alert_email          = var.alert_email
}

module "cloudtrail" {
  source = "../../modules/cloudtrail"

  name_prefix = local.name_prefix
}
