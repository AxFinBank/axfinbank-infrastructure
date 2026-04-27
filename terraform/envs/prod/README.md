# prod environment

Same composition as `envs/dev` with:
- `local.environment = "prod"`
- `node_desired_size`: 6+, `instance_types`: `m7g.xlarge`
- RDS `multi_az = true`, `deletion_protection = true`, `backup_retention = 30`
- Redis `num_cache_clusters = 3` (one per AZ)
- MSK `number_of_broker_nodes = 3` minimum, on `kafka.m7g.large` or larger

Remote state bucket: `axfinbank-tfstate-prod`. Access gated behind the
production IAM role — humans never apply directly; ArgoCD + GitHub Actions
run `terraform apply` on merge to `main`.
