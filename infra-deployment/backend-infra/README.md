# backend-infra — Overview

This folder should contain Terraform code that provisions backend platform resources required by the application.

Recommended contents

- `main.tf` — root composition that calls modules.
- `variables.tf` — environment/configuration variables.
- `outputs.tf` — exported values for other roots.
- `providers.tf` — provider configurations (prefer to load credentials via environment or CI).
- `modules/` — reusable modules (e.g., `rds`, `ecr`, `ecs-service`, `iam`).
- `env/` — environment-specific `tfvars` files (e.g., `dev.tfvars`, `prod.tfvars`).

Resources typically provisioned here

- RDS (Postgres) with secure parameter groups
- ECR repository for backend containers
- ECS or EC2 resources (clusters, services)
- IAM roles and policies for services
- Secrets Manager / SSM parameters for application secrets

Notes and conventions

- Use module inputs to minimize duplication across environments.
- Store remote state in an S3 bucket with DynamoDB locking (one bucket per org or shared with path prefixes).
- Protect production with `prevent_destroy` or manual approvals in CI.

Example local workflow

1. `cd backend-infra && terraform init`
2. `terraform workspace select dev || terraform workspace new dev`
3. `terraform plan -var-file=env/dev.tfvars`
4. `terraform apply -var-file=env/dev.tfvars`

See the `network-infra/` README for VPC and networking requirements.
