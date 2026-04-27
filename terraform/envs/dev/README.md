# dev environment

```bash
terraform init
terraform plan
terraform apply
```

Staging and prod clone this layout but bump instance sizes and enable
multi-AZ/deletion-protection. Each env has its own S3 state backend — see
the commented `backend "s3"` block in `main.tf`.
