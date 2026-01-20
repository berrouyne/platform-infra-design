# Platform Infrastructure Design – Take-Home Exercise

This repository contains a simplified infrastructure and platform design for a
security-sensitive B2B SaaS application.

The objective of this submission is **not** to deliver a production-ready system,
but to demonstrate how I think about:

- Infrastructure-as-Code structure and boundaries
- Least-privilege IAM and separation of duties
- Secure CI/CD and deployment workflows
- Secrets and production data access
- Blast-radius reduction and auditability

All design choices were made with a **2–3 hour timebox** in mind.

---

## Repository Structure

```
.
├── terraform/
│   ├── envs/
│   │   ├── staging/
│   │   └── production/
│   └── modules/
│       ├── network/
│       ├── iam/
│       ├── compute/
│       ├── database/
│       └── cache/
├── IAM_DESIGN.md
├── CI_CD_DESIGN.md
├── SECURITY_NOTES.md
└── README.md
```

### Terraform layout
- **Modules** represent reusable building blocks with clear responsibilities
  (network, compute, data, IAM).
- **Environments** (staging and production) act as entry points that wire modules
  together.
- Staging and production are intentionally separated to reduce blast radius and
  prevent accidental cross-environment changes.

---

## High-Level Architecture

- **Network**
  - One VPC per environment
  - Public subnets for ingress components (e.g. load balancers)
  - Private subnets for application and data workloads
- **Compute**
  - API service and background worker
  - Container-based, running on ECS with Fargate
  - Shared cluster, separate services
- **Data**
  - Managed PostgreSQL (RDS)
  - Redis (ElastiCache) for caching and ephemeral data
- **IAM**
  - Separate roles for:
    - Application runtime
    - CI/CD system
    - Human operators

---

## Key Design Decisions & Trade-offs

### Why ECS on Fargate
- Lower operational overhead than managing Kubernetes
- Fewer moving parts for a small team
- Still enforces strong isolation via IAM roles and VPC networking

### Environment separation
- Staging and production are treated as separate environments
- Separate Terraform state and IAM roles per environment
- Reduces the risk of accidental production impact

### Minimal but intentional scope
Some elements are intentionally simplified:
- No autoscaling policies
- No load balancer configuration
- No secret values in Terraform

These choices keep the focus on structure, security boundaries, and intent rather
than exhaustive implementation details.

---

## IAM, CI/CD, and Security

Detailed design notes are provided in the following documents:

- **IAM_DESIGN.md** – IAM roles, least privilege, and separation of duties
- **CI_CD_DESIGN.md** – Secure deployment flow, approvals, and rollback strategy
- **SECURITY_NOTES.md** – Secrets management and production data access

Together, these documents explain how unsafe patterns such as shared admin
accounts, laptop-based deploys, and exposed secrets are avoided.

---

## Assumptions

- AWS is used as the cloud provider
- Terraform is the primary Infrastructure-as-Code tool
- The application consists of an API and a background worker
- PostgreSQL and Redis are the only stateful services in scope

---

## What I Would Add With More Time

With more time, I would extend this design with:

- Organization-level guardrails (SCPs)
- Canary or progressive deployments
- Automated secret rotation
- More detailed observability (metrics, alerts, dashboards)
- Policy-as-code validation for Terraform and IAM

---

## How to Read This Submission

1. Start with this README for context and assumptions
2. Review the Terraform structure to understand the infrastructure layout
3. Read the IAM, CI/CD, and security documents for deeper reasoning and trade-offs

This submission is intentionally designed to be easy to reason about, auditable,
and safe to operate in a growing startup environment.
