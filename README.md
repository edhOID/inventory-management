# Inventory Management — Project Overview

This repository is an inventory management web application (tutorial origin), packaged here as a working project with application code, deployment notes, and infrastructure guidance. The goal of this documentation is to make the project reproducible, maintainable, and ready to be deployed via Terraform + CI/CD in AWS.

## Architecture Diagrams

These diagrams are provided as Mermaid blocks that GitHub renders in README files.

**Overall Architecture**

```mermaid
flowchart LR
	User["User (Browser / Mobile)"] -->|HTTPS| CDN["CDN / CloudFront / Vercel"]
	CDN --> Frontend["Next.js Frontend"]
	Frontend -->|API calls| APIGW["API Gateway / ALB"]
	APIGW --> Backend["Backend (ECS / EC2 / Fargate / EKS)"]
	Backend --> DB["Postgres (RDS)"]
	Backend --> S3["S3 (assets/uploads)"]
	Backend --> ECR["ECR (container images)"]
	DNS["Route53 / DNS"] --> CDN
	DNS --> APIGW
```

**Infrastructure Layer**

```mermaid
flowchart TB
	subgraph AWS["AWS Infrastructure"]
		Route53["Route53 (DNS)"] --> ACM["ACM (TLS)"]
		ACM --> CDN["CloudFront / CDN"]
		ACM --> ALB["ALB / API Gateway"]
		ALB --> ECS["ECS / EC2 / Fargate / EKS (private subnets)"]
		ECS --> RDS["RDS (Postgres) (private)"]
		ECS --> S3["S3 (assets)"]
		CI["CI/CD"] --> ECR["ECR (images)"]
		ECR --> ECS
	end
```

**Frontend Layer**

```mermaid
sequenceDiagram
	participant Browser as Browser
	participant CDN as CDN/Hosting
	participant Frontend as Frontend\n(Next.js)
	participant API as Backend API

	Browser->>CDN: GET HTML/CSS/JS
	CDN-->>Browser: 200 OK (assets)
	Browser->>API: XHR/Fetch (JSON)
	API-->>Browser: JSON responses
```

**Backend Layer**

```mermaid
flowchart LR
	CI["CI/CD (build & push)"] -->|push image| ECR["ECR"]
	ECR -->|deploy| Deploy["ECS / EC2 / Fargate"]
	Deploy --> Service["App Service (Node/Express)"]
	Service --> Prisma["Prisma ORM"]
	Prisma --> RDS["RDS (Postgres)"]
	Service --> S3["S3 (uploads/assets)"]
	Service --> Secrets["Secrets Manager / SSM"]
```

---

## Architecture & Implementation
│                                           │ Backend (ECS/EC2/  │                      │    │
│                                           │ Fargate / EKS)     │                      │    │
│                                           └────────────────────┘                      │    │
│                                                    │  │  │                              │    │
│                         ┌──────────────────────────┬─┴──┴──────────┬───────────────────┘    │
│                         │                          │             │    │                         │
│                   ┌──────────┐               ┌──────────┐   ┌──────────┐                    │
│                   │  RDS     │               │   S3     │   │   ECR    │                    │
│                   │(Postgres)│               │(assets)  │   │(images)  │                    │
│                   └──────────┘               └──────────┘   └──────────┘                    │
│                                                                                         │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```

Infrastructure Layer (networking & infra services)

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                                  Infrastructure Layer (AWS)                             │
│                                                                                         │
│  VPC (multi-AZ)                                                                         │
│  ┌────────────────────┐   ┌────────────────────┐   ┌────────────────────┐              │
│  │ Public Subnets     │   │ Private Subnets    │   │ Isolated Subnets   │              │
│  │ (ALB, NAT GW)      │   │ (ECS/EKS, Fargate) │   │ (RDS)              │              │
│  └────────────────────┘   └────────────────────┘   └────────────────────┘              │
│       │                         │                        │                              │
│       ▼                         ▼                        ▼                              │
│  ┌──────────┐              ┌──────────┐            ┌──────────┐                         │
│  │ ALB /    │─────────────▶│ ECS /    │───────────▶│  RDS     │                         │
│  │ API GW   │              │ Services │            │ (DB)     │                         │
│  └──────────┘              └──────────┘            └──────────┘                         │
│       │                         │                        │                              │
│       │                         ▼                        │                              │
│  ┌──────────┐              ┌──────────┐            ┌──────────┐                         │
│  │ Route53  │─────────────▶│ ACM Cert │───────────▶│  S3 /    │                         │
│  │ (DNS)    │              │ (TLS)    │            │  ECR     │                         │
│  └──────────┘              └──────────┘            └──────────┘                         │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```

Frontend Layer

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                                    Frontend Layer                                       │
│                                                                                         │
│  Browser / Client                                                                       │
│    ┌──────────────────────────┐                                                           │
│    │ CDN / CloudFront / Vercel │                                                           │
│    └──────────────────────────┘                                                           │
│             │                                                                          │
│             ▼                                                                          │
│    ┌──────────────────────────┐                                                          │
│    │ Next.js (SSR / SSG / API) │                                                          │
│    └──────────────────────────┘                                                          │
│             │                                                                          │
│             ▼                                                                          │
│    ┌──────────────────────────┐                                                          │
│    │ Calls Backend API (HTTPS) │                                                          │
│    └──────────────────────────┘                                                          │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```
---

## Architecture & Implementation

### Overview

This section documents key architecture decisions and the primary implementation files you can use or extend when implementing the Terraform-based infrastructure and backend/frontend services.

### New / Important Files (planned)

The examples below follow the repository layout under `infra-deployment/` and the application code in `client/` and `server/`.

- `infra-deployment/backend-infra/main.tf`
	- Root Terraform composition that calls modules like `rds`, `ecr`, and `ecs-service`.

- `infra-deployment/backend-infra/modules/rds/main.tf`
	- Provisions a Postgres instance (RDS). Inputs: `subnet_ids`, `db_username`, `db_password`. Output: `endpoint`.

- `infra-deployment/backend-infra/modules/ecr/main.tf`
	- Creates an ECR repository to host built backend images. Inputs: `name_prefix`, `environment`. Output: `repository_url`.

- `infra-deployment/frontend-infra/main.tf` (example)
	- Composes `s3-website`, `cloudfront`, `acm` modules. CI uploads built static assets.

- `infra-deployment/network-infra/modules/vpc/main.tf` (example)
	- Creates VPC, public/private subnets, NAT gateways, and route tables. Outputs subnet IDs and security group IDs for other roots.

### Example file contract (module `rds`)

`infra-deployment/backend-infra/modules/rds/variables.tf` — expected variables

| Variable | Type | Description |
|---|---:|---|
| `subnet_ids` | `list(string)` | Private subnet IDs to place the DB in |
| `db_username` | `string` | Admin DB username |
| `db_password` | `string` (sensitive) | Admin password (store in secrets manager for prod) |

`infra-deployment/backend-infra/modules/rds/outputs.tf`

| Output | Description |
|---|---|
| `endpoint` | Connection endpoint for the DB (use in backend env or secrets) |

### Backend service notes

- `server/` contains the Node/Express backend and Prisma schema in `server/prisma/schema.prisma`.
- For local development use a Docker Postgres, `prisma migrate dev`, and `prisma db seed` (seed files in `server/prisma/seedData`).

### CI / CD (example)

- `/.github/workflows/terraform.yml` (recommended)
	- Stages: `lint` (terraform fmt / tflint), `plan` (terraform plan with `dev.tfvars`), `apply` (protected; manual for prod).
- `/.github/workflows/frontend.yml` and `backend.yml` to build, test, and push artifacts (frontend -> S3; backend -> ECR).

If you'd like, I can now generate the example `frontend-infra` and `network-infra` Terraform roots (runnable examples), add the sample GitHub Actions workflows, and remove the empty legacy folders. Confirm which of those to proceed with.


Backend Layer

```
┌─────────────────────────────────────────────────────────────────────────────────────────┐
│                                    Backend Layer                                        │
│                                                                                         │
│  CI/CD (build & push)                                                                  │
│    ┌────────────┐   push images  ┌───────────┐                                         │
│    │ GitHub /   │ ─────────────▶ │   ECR     │                                         │
│    │ Actions    │                 └───────────┘                                         │
│    └────────────┘                      │                                                   │
│                                         ▼                                                  │
│  ┌──────────────────────────────┐   ┌──────────────────────────┐   ┌──────────────────┐  │
│  │ App Service (ECS / EC2)      │──▶│ Prisma ORM / API Layer   │──▶│ RDS (Postgres)   │  │
│  │ - env vars / secrets         │   │ - DB queries / services  │   └──────────────────┘  │
│  └──────────────────────────────┘   └──────────────────────────┘                          │
│         │                                                                                 │
│         ▼                                                                                 │
│      S3 (uploads, assets)                                                                 │
└─────────────────────────────────────────────────────────────────────────────────────────┘
```

