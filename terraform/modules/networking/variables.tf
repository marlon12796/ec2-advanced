variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
  default     = "ecs-advanced"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "Map of public subnets with CIDR block and availability zone"
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
  default = {
    a = {
      cidr_block        = "10.0.1.0/24"
      availability_zone = "us-east-1a"
    }
    b = {
      cidr_block        = "10.0.2.0/24"
      availability_zone = "us-east-1b"
    }
  }
}

variable "private_subnets" {
  description = "Map of private subnets with CIDR block and availability zone"
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))
  default = {
    a = {
      cidr_block        = "10.0.11.0/24"
      availability_zone = "us-east-1a"
    }
    b = {
      cidr_block        = "10.0.12.0/24"
      availability_zone = "us-east-1b"
    }
  }
}
