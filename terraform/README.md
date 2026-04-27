# Terraform

Per-environment root modules in `envs/{dev,staging,prod}` compose the reusable
modules in `modules/`. Each env has its own remote backend (S3 + DynamoDB lock)
and its own tfstate — never share state across environments.

## Layout

```
modules/
  vpc/                  Three-AZ VPC, public + private subnets, NAT gateways
  eks-cluster/          EKS control plane + managed node groups
  rds-postgres/         Multi-AZ Postgres for ledger/accounts/transactions
  redis-elasticache/    Redis cluster (idempotency, locks, rate limiting)
  msk-kafka/            Managed Kafka (MSK) cluster with in-flight encryption
envs/
  dev/
  staging/
  prod/
```

## Usage

```bash
cd envs/dev
terraform init
terraform plan  -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

## Naming

All AWS resources are tagged with:
- `Project = axfinbank`
- `Environment = {dev|staging|prod}`
- `ManagedBy = terraform`

EKS cluster: `axfinbank-{env}`
RDS instances: `axfinbank-{env}-{db}` (e.g. `axfinbank-dev-ledger`)
MSK cluster: `axfinbank-{env}-kafka`
