# infra
Terraform monorepo

## Layout
- infra-bootstrap/ : Remote state backend (S3) and lock (S3 lockfile)
- stacks/          : App/service stacks (e.g. s3-hello)

## How to
```bash
# bootstrap (create state bucket once)
cd infra-bootstrap && terraform init && terraform apply

# work on a stack
cd ../stacks/s3-hello
terraform init -reconfigure -migrate-state   # 初回 or backend変更時
terraform plan
terraform apply