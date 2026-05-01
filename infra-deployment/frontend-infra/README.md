# frontend-infra — Overview

This folder should contain Terraform code and configuration for hosting the frontend application and DNS.

Recommended contents

- `main.tf`, `variables.tf`, `outputs.tf`, `providers.tf`
- `modules/` — reusable modules for `s3-website`, `cloudfront`, `acm`, and `route53` records.
- `env/` — environment-specific `tfvars` such as `dev.tfvars`, `prod.tfvars`.

Resources typically provisioned here

- S3 bucket for static assets or build artifacts
- CloudFront distribution for CDN + TLS
- ACM certificate (us-east-1 for CloudFront)
- Route53 records and optional DNS validation

Deployment notes

- Build the Next.js app into static artifacts (if using SSG) or host on Vercel/Amplify.
- For S3 + CloudFront, upload build artifacts (CI pipeline) and invalidate CloudFront cache as part of deploy.

Example CI steps

1. Build frontend artifact using `npm run build` in `client/`.
2. Upload `out/` or build folder to S3 bucket created by Terraform.
3. Run CloudFront invalidation.
