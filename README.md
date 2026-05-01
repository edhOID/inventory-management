# Inventory Management — Project Overview

This repository is an inventory management web application with example Terraform roots, a Node/Next.js application, and CI/CD guidance. The README below uses GitHub-renderable Mermaid diagrams for clear architecture visualization and links to the infra examples under `infra-deployment/`.

## Diagrams (rendered with Mermaid)

### Overall Architecture

```mermaid
flowchart LR
	subgraph Client
		U["User (Browser / Mobile)"]
	end

	subgraph Edge
		CDN["CDN / CloudFront / Vercel"]
	end

	subgraph App
		F["Next.js Frontend"]
		API["API (ALB / API Gateway)"]
		B["Backend (ECS / Fargate / EKS)"]
	end

	subgraph Data
		DB["RDS (Postgres)"]
		S3["S3 (assets/uploads)"]
		ECR["ECR (images)"]
	end

	U -->|HTTPS| CDN --> F
	F -->|HTTPS / JSON| API --> B
	B --> DB
	B --> S3
	CI["CI/CD (GitHub Actions)"] --> ECR --> B
	DNS["Route53 / DNS"] --> CDN
	DNS --> API
```

### Infrastructure Layer (logical)

```mermaid
flowchart TB
	subgraph AWS["AWS Infrastructure"]
		Route53["Route53 (DNS)"] --> ACM["ACM (TLS)"]
		ACM --> CDN["CloudFront / CDN"]
		ACM --> ALB["ALB / API Gateway"]
		ALB --> ECS["ECS / EC2 / Fargate / EKS (private subnets)"]
		ECS --> RDS["RDS (Postgres) (private)"]
		ECS --> S3["S3 (assets)"]
		CI["CI/CD (Actions)"] --> ECR["ECR (images)"] --> ECS
	end
```

### Frontend Flow

```mermaid
sequenceDiagram
	participant Browser as Browser
	participant CDN as CDN/Hosting
	participant Frontend as Next.js
	participant API as Backend API

	Browser->>CDN: Request page / assets
	CDN-->>Browser: HTML, CSS, JS (cached)
	Browser->>API: Fetch / GraphQL / JSON
	API-->>Browser: JSON response
```

### Backend & CI/CD

```mermaid
flowchart LR
	CI["CI/CD (build/test)"] -->|push image| ECR["ECR"]
	ECR -->|deploy| ECS["ECS / Fargate / EKS"]
	ECS --> Service["App (Node/Express)"]
	Service --> Prisma["Prisma ORM"] --> RDS
	Service --> S3
	Service --> Secrets["Secrets Manager / SSM"]
```

---

## Architecture & Implementation

### Overview

This section documents key architecture choices and the primary implementation files you can use or extend. The repo follows this layout:

- `client/` — Next.js frontend
- `server/` — Node backend with Express + Prisma
- `infra-deployment/` — Terraform example roots and modules (backend-infra, frontend-infra, network-infra)

### Important files / roots

- `infra-deployment/backend-infra/main.tf` — Root composition that calls modules such as `rds`, `ecr`, and `ecs-service`.
- `infra-deployment/backend-infra/modules/rds/` — Example RDS module (Postgres).
- `infra-deployment/backend-infra/modules/ecr/` — Example ECR module.
- `infra-deployment/frontend-infra/` — Example root for hosting (S3/CloudFront or Vercel guidance).
- `infra-deployment/network-infra/modules/vpc/` — Example VPC + subnets module.

### Example module contract — `rds`

`infra-deployment/backend-infra/modules/rds/variables.tf` — expected inputs

| Variable | Type | Description |
|---|---:|---|
| `subnet_ids` | `list(string)` | Private subnet IDs for DB placement |
| `db_username` | `string` | DB admin username |
| `db_password` | `string` (sensitive) | DB admin password (use Secrets Manager for prod) |

`infra-deployment/backend-infra/modules/rds/outputs.tf`

| Output | Description |
|---|---|
| `endpoint` | RDS connection endpoint (use in backend env/secret) |

### Backend notes

- `server/` contains the API and the Prisma schema under `server/prisma/`.
- Local dev: run Postgres in Docker, then `prisma migrate dev` and `prisma db seed` (seed files located in `server/prisma/seedData`).

### CI / CD (recommended)

- `/.github/workflows/terraform.yml` — Lint, plan and (protected) apply for Terraform roots.
- `/.github/workflows/frontend.yml` — Build frontend, run tests, and publish static assets to S3 or Vercel.
- `/.github/workflows/backend.yml` — Build backend, run tests, build/push Docker image to ECR, and deploy.

If you'd like, I can now:

- generate runnable `frontend-infra` and `network-infra` Terraform roots,
- add the sample GitHub Actions workflows noted above, and
- remove or add README redirects for any legacy empty infra folders.

Tell me which of those you'd like me to create next.

### Visual Diagrams

Below are compact, GitHub-compatible Mermaid diagrams for the sections above — these avoid HTML tags and use \n for line breaks.

Repo layout (Overview)

```mermaid
flowchart LR
	client["client/\nNext.js"]
	server["server/\nNode + Prisma"]
	infra["infra-deployment/\nTerraform roots"]
	client --> server
	server --> infra
```

Important files / roots

```mermaid
flowchart LR
	backend["backend-infra/main.tf"]
	rds_mod["modules/rds"]
	ecr_mod["modules/ecr"]
	frontend_root["frontend-infra/"]
	network_root["network-infra/"]

	backend --> rds_mod
	backend --> ecr_mod
	frontend_root --> infra
	network_root --> backend
```

Example module contract — `rds`

```mermaid
flowchart LR
	subgraph rds_mod["infra-deployment/.../modules/rds"]
		inputs["Inputs:\n- subnet_ids (list)\n- db_username\n- db_password (sensitive)"]
		module["RDS Module"]
		outputs["Outputs:\n- endpoint"]
	end
	inputs --> module --> outputs
```

Backend notes (local dev + runtime)

```mermaid
flowchart LR
	local_dev["Local dev\nDocker Postgres"]
	server_app["server/\nNode/Express"]
	prisma["Prisma\nORM"]
	rds["RDS\n(production)"]
	s3["S3\n(assets)"]

	local_dev --> prisma --> server_app
	server_app --> rds
	server_app --> s3
```

CI / CD (recommended)

```mermaid
flowchart LR
	push["Push to GitHub"]
	terraform[".github/workflows/\nterraform.yml"]
	frontend_ci[".github/workflows/\nfrontend.yml"]
	backend_ci[".github/workflows/\nbackend.yml"]
	ecr["ECR"]
	s3["S3 / CloudFront"]
	ecs["ECS / Fargate / EKS"]

	push --> terraform
	push --> frontend_ci --> s3
	push --> backend_ci --> ecr --> ecs
	terraform --> infra["infra roots\n(network/backend/frontend)"]
```

---

## Quick links

- Repo: https://github.com/EdhOID/inventory-management
- Client: `client/`
- Server: `server/`
- Infra examples: `infra-deployment/`


