terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = { source = "hashicorp/aws", version = ">= 5.0" }
  }
}

variable "environment" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for the DB subnet group"
  type        = list(string)
}

variable "allowed_security_group_ids" {
  description = "Security groups (e.g. EKS node SGs) allowed to connect on 5432"
  type        = list(string)
  default     = []
}

variable "databases" {
  description = "Map of logical db name => RDS instance config (one instance per service DB)"
  type = map(object({
    instance_class     = string
    allocated_storage  = number
    multi_az           = bool
  }))
  default = {
    ledger       = { instance_class = "db.t4g.medium", allocated_storage = 50, multi_az = true }
    accounts     = { instance_class = "db.t4g.medium", allocated_storage = 20, multi_az = true }
    transactions = { instance_class = "db.t4g.medium", allocated_storage = 50, multi_az = true }
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}

resource "aws_db_subnet_group" "this" {
  name       = "axfinbank-${var.environment}"
  subnet_ids = var.subnet_ids
  tags       = var.tags
}

resource "aws_security_group" "this" {
  name        = "axfinbank-${var.environment}-postgres"
  description = "AxFinBank Postgres access"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = var.allowed_security_group_ids
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

resource "random_password" "master" {
  for_each = var.databases
  length   = 24
  special  = false
}

resource "aws_db_instance" "this" {
  for_each = var.databases

  identifier              = "axfinbank-${var.environment}-${each.key}"
  engine                  = "postgres"
  engine_version          = "16.3"
  instance_class          = each.value.instance_class
  allocated_storage       = each.value.allocated_storage
  storage_encrypted       = true
  multi_az                = each.value.multi_az
  db_name                 = "axfinbank_${each.key}"
  username                = "axfinbank_${each.key}_app"
  password                = random_password.master[each.key].result
  db_subnet_group_name    = aws_db_subnet_group.this.name
  vpc_security_group_ids  = [aws_security_group.this.id]
  backup_retention_period = var.environment == "prod" ? 30 : 7
  deletion_protection     = var.environment == "prod"
  skip_final_snapshot     = var.environment != "prod"
  apply_immediately       = var.environment != "prod"

  tags = merge(var.tags, {
    Project     = "axfinbank"
    Environment = var.environment
    Database    = each.key
    ManagedBy   = "terraform"
  })
}

output "endpoints" {
  description = "Map of db-name => endpoint"
  value       = { for k, v in aws_db_instance.this : k => v.endpoint }
}

output "security_group_id" {
  value = aws_security_group.this.id
}
