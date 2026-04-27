terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = { source = "hashicorp/aws", version = ">= 5.0" }
  }

  # Configure remote state per-env. Uncomment after the backend bucket exists.
  # backend "s3" {
  #   bucket         = "axfinbank-tfstate-dev"
  #   key            = "envs/dev/terraform.tfstate"
  #   region         = "eu-central-1"
  #   dynamodb_table = "axfinbank-tfstate-lock"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "eu-central-1"
}

locals {
  environment = "dev"
  tags = {
    Project     = "axfinbank"
    Environment = local.environment
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source               = "../../modules/vpc"
  environment          = local.environment
  cidr_block           = "10.40.0.0/16"
  availability_zones   = ["${var.region}a", "${var.region}b", "${var.region}c"]
  public_subnet_cidrs  = ["10.40.0.0/20",  "10.40.16.0/20", "10.40.32.0/20"]
  private_subnet_cidrs = ["10.40.64.0/20", "10.40.80.0/20", "10.40.96.0/20"]
  tags                 = local.tags
}

module "eks" {
  source             = "../../modules/eks-cluster"
  environment        = local.environment
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.private_subnet_ids
  node_instance_types = ["t3.large"]
  node_desired_size  = 3
  tags               = local.tags
}

module "rds" {
  source     = "../../modules/rds-postgres"
  environment = local.environment
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids
  tags       = local.tags
}

module "redis" {
  source     = "../../modules/redis-elasticache"
  environment = local.environment
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids
  num_cache_clusters = 2
  tags       = local.tags
}

module "kafka" {
  source     = "../../modules/msk-kafka"
  environment = local.environment
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids
  number_of_broker_nodes = 3
  tags       = local.tags
}

output "eks_cluster_name"   { value = module.eks.cluster_name }
output "rds_endpoints"      { value = module.rds.endpoints }
output "redis_endpoint"     { value = module.redis.primary_endpoint }
output "kafka_bootstrap"    { value = module.kafka.bootstrap_brokers_tls }
