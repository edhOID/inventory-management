# network-infra — Overview

This folder contains Terraform code for networking: VPC, subnets, routing, security groups, NAT and endpoints.

Recommended contents

- `main.tf`, `variables.tf`, `outputs.tf`, `providers.tf`
- `modules/` — `vpc`, `subnet`, `nat-gateway`, `route-table`, `security-group`.
- `env/` — environment-specific tfvars files.

Design guidance

- Create public and private subnets across multiple availability zones for resilience.
- Attach NAT gateways for private subnets needing egress.
- Use security groups with least privilege; restrict DB access to backend service security group only.
- Provide VPC endpoints for S3 and DynamoDB to reduce internet egress.

State and dependencies

- Export VPC ID, subnet IDs and security group IDs as outputs so `backend-infra` and `frontend-infra` can reference them.
- Use remote state data sources to read network outputs from other roots.
