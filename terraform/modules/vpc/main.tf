terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = { source = "hashicorp/aws", version = ">= 5.0" }
  }
}

# Three-AZ VPC with public + private subnets, NAT per AZ.
# Uses the community terraform-aws-modules/vpc module as the implementation.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.8"

  name = "axfinbank-${var.environment}"
  cidr = var.cidr_block

  azs             = var.availability_zones
  public_subnets  = var.public_subnet_cidrs
  private_subnets = var.private_subnet_cidrs

  enable_nat_gateway   = true
  single_nat_gateway   = var.environment != "prod"   # cost saving in non-prod
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(var.tags, {
    Project     = "axfinbank"
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}
